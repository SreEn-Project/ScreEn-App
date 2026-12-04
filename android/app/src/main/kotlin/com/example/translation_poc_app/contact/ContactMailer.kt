package com.example.translation_poc_app.contact

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import com.example.translation_poc_app.BuildConfig
import com.example.translation_poc_app.bridge.ContactHostApi
import com.example.translation_poc_app.bridge.ContactMail
import com.example.translation_poc_app.bridge.ContactOnlineResult
import com.example.translation_poc_app.bridge.OnlineInquiry
import java.io.File
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** 문의 첨부 파일을 메일 앱에 넘기는 FileProvider. 다른 라이브러리의 FileProvider와 겹치지 않게 따로 둔다. */
class ContactFileProvider : FileProvider()

/**
 * 문의하기: 스크린샷 고르기, 앱에서 바로 보내기([InquiryUploader]), 메일 작성 화면 열기.
 * 고른 이미지는 `cache/contact/`에 복사해 두고 메일 앱에는 그 복사본의 읽기 권한만 준다.
 */
class ContactMailer(private val activity: Activity) : ContactHostApi {
    private var picking: CompletableDeferred<List<Uri>>? = null

    private val folder: File get() = File(activity.cacheDir, FOLDER)

    private val uploader = InquiryUploader(activity.applicationContext, BuildConfig.CONTACT_ENDPOINT)

    /** 앱이 복사해 둔 첨부만 다룬다. */
    private fun attachments(paths: List<String>) = paths.map(::File).filter { it.isFile && it.parentFile == folder }

    override fun canSendOnline(): Boolean = uploader.available

    override suspend fun sendOnline(inquiry: OnlineInquiry): ContactOnlineResult {
        if (!uploader.available) return ContactOnlineResult.UNAVAILABLE
        val info = if (inquiry.includeDeviceInfo) deviceInfo() else ""
        val files = attachments(inquiry.screenshots)
        val result = withContext(Dispatchers.IO) {
            uploader.send(inquiry.subject, inquiry.message, inquiry.replyTo, info, files)
        }
        return when (result) {
            UploadResult.SENT -> ContactOnlineResult.SENT
            UploadResult.LIMITED -> ContactOnlineResult.LIMITED
            UploadResult.FAILED -> ContactOnlineResult.FAILED
        }
    }

    override suspend fun pickScreenshots(max: Long): List<String> {
        picking?.complete(emptyList())
        val result = CompletableDeferred<List<Uri>>().also { picking = it }
        val intent = Intent(Intent.ACTION_GET_CONTENT)
            .setType("image/*")
            .addCategory(Intent.CATEGORY_OPENABLE)
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        try {
            activity.startActivityForResult(intent, REQUEST_PICK)
        } catch (e: ActivityNotFoundException) {
            result.complete(emptyList())
        }
        val uris = result.await().take(max.toInt())
        if (uris.isEmpty()) return emptyList()
        return withContext(Dispatchers.IO) { copy(activity, uris) }
    }

    /** [Activity.onActivityResult]를 그대로 넘겨받는다. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_PICK) return
        val uris = if (resultCode != Activity.RESULT_OK || data == null) {
            emptyList()
        } else {
            data.clipData?.let { clip -> (0 until clip.itemCount).map { clip.getItemAt(it).uri } }
                ?: listOfNotNull(data.data)
        }
        picking?.complete(uris)
        picking = null
    }

    private fun copy(context: Context, uris: List<Uri>): List<String> {
        folder.mkdirs()
        // 사진은 나눠서 더할 수 있으므로 앞서 고른 복사본은 두고, 오래된 것만 지운다.
        val now = System.currentTimeMillis()
        folder.listFiles()?.filter { now - it.lastModified() > KEEP_MS }?.forEach { it.delete() }
        return uris.mapIndexedNotNull { i, uri ->
            val extension = MimeTypeMap.getSingleton()
                .getExtensionFromMimeType(context.contentResolver.getType(uri)) ?: "png"
            val file = File(folder, "screenshot-$now-${i + 1}.$extension")
            runCatching {
                context.contentResolver.openInputStream(uri)!!.use { input ->
                    file.outputStream().use { input.copyTo(it) }
                }
                file.absolutePath
            }.getOrNull()
        }
    }

    override suspend fun composeEmail(mail: ContactMail): Boolean {
        val body = if (mail.includeDeviceInfo) mail.body + "\n\n---\n" + deviceInfo() else mail.body
        val files = attachments(mail.screenshots)
        val intent = if (files.isEmpty()) Intent(Intent.ACTION_SENDTO, MAILTO) else attachmentIntent(files)
        if (mail.recipient.isNotBlank()) intent.putExtra(Intent.EXTRA_EMAIL, arrayOf(mail.recipient))
        intent.putExtra(Intent.EXTRA_SUBJECT, mail.subject)
        intent.putExtra(Intent.EXTRA_TEXT, body)
        return try {
            activity.startActivity(if (files.isEmpty()) intent else forMailApps(intent) ?: return false)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    private fun attachmentIntent(files: List<File>): Intent {
        val uris = ArrayList(files.map { FileProvider.getUriForFile(activity, activity.packageName + AUTHORITY, it) })
        return Intent(if (uris.size == 1) Intent.ACTION_SEND else Intent.ACTION_SEND_MULTIPLE).apply {
            type = IMAGE
            if (uris.size == 1) {
                putExtra(Intent.EXTRA_STREAM, uris.first())
            } else {
                putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
            }
            clipData = ClipData.newRawUri(null, uris.first()).also { clip ->
                uris.drop(1).forEach { clip.addItem(ClipData.Item(it)) }
            }
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
    }

    /**
     * 첨부가 있는 [send]를 메일 앱에만 보낸다. 메일 앱이 하나도 없으면 null.
     * `selector`에 `mailto:`를 두는 방식은 쓰지 않는다: 이미지 타입까지 맞춰 찾게 되어 아무 앱도 걸리지 않는다.
     */
    private fun forMailApps(send: Intent): Intent? {
        val mailto = activities(Intent(Intent.ACTION_SENDTO, MAILTO))
        if (mailto.isEmpty()) return null
        val receivers = activities(Intent(send.action).setType(IMAGE))
        val targets = mailSendTargets(mailto, receivers)
        // 메일 앱이 이미지를 받지 않으면 첨부를 버리지 않고 공유 목록 전체를 보여 준다.
        if (targets.isEmpty()) return Intent.createChooser(send, null)
        if (targets.size == 1) return Intent(send).setComponent(targets.first().component())
        val others = (receivers - targets.toSet()).map { it.component() }
        return Intent.createChooser(send, null)
            .putExtra(Intent.EXTRA_EXCLUDE_COMPONENTS, others.toTypedArray())
    }

    private fun activities(intent: Intent): List<AppActivity> =
        activity.packageManager.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
            .map { AppActivity(it.activityInfo.packageName, it.activityInfo.name) }

    private fun AppActivity.component() = ComponentName(packageName, name)

    private fun deviceInfo(): String {
        val info = activity.packageManager.getPackageInfo(activity.packageName, 0)
        return "앱 ${info.versionName} (${PackageInfoCompat.getLongVersionCode(info)})\n" +
            "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})\n" +
            "기기 ${Build.MANUFACTURER} ${Build.MODEL}"
    }

    private companion object {
        val MAILTO: Uri = Uri.parse("mailto:")
        const val IMAGE = "image/*"
        const val REQUEST_PICK = 4711
        const val FOLDER = "contact"
        const val AUTHORITY = ".contact"
        const val KEEP_MS = 24 * 60 * 60 * 1000L
    }
}
