/**
 * ScreEn 문의 받기 (FL-06). Google Apps Script 웹 앱.
 * 앱이 보낸 문의를 확인해 스크립트 속성 RECIPIENT 주소로 메일을 보낸다. 사진은 첨부한다.
 * 설정 방법: docs/contact-apps-script.md
 */
var LIMITS = {
  body: 5 * 1000 * 1000, // 요청 전체 글자 수
  subject: 100,
  message: 1000,
  replyTo: 254,
  deviceInfo: 300,
  images: 3,
  imageBytes: 1500 * 1000, // 사진 한 장
  perDay: 50 // 모든 기기를 합친 하루 메일 수
};

function doPost(e) {
  try {
    var raw = e && e.postData && e.postData.contents;
    if (!raw || raw.length > LIMITS.body) return answer_('too_large');

    var inquiry = parse_(raw);
    if (!inquiry) return answer_('invalid');

    var recipient = PropertiesService.getScriptProperties().getProperty('RECIPIENT');
    if (!recipient) return answer_('not_configured');
    if (!takeQuota_()) return answer_('limit');

    var text = inquiry.message;
    if (inquiry.replyTo) text += '\n\n답장 받을 이메일: ' + inquiry.replyTo;
    if (inquiry.deviceInfo) text += '\n\n---\n' + inquiry.deviceInfo;

    var options = { name: 'ScreEn 문의', attachments: inquiry.images };
    if (inquiry.replyTo) options.replyTo = inquiry.replyTo;
    MailApp.sendEmail(recipient, inquiry.subject, text, options);
    return answer_(null);
  } catch (error) {
    console.error(error);
    return answer_('error');
  }
}

/** 모양과 길이를 확인한다. 맞지 않으면 null. */
function parse_(raw) {
  var data;
  try {
    data = JSON.parse(raw);
  } catch (error) {
    return null;
  }
  if (!data || typeof data !== 'object') return null;

  var message = text_(data.message, LIMITS.message);
  var subject = text_(data.subject, LIMITS.subject);
  var replyTo = text_(data.replyTo, LIMITS.replyTo);
  var deviceInfo = text_(data.deviceInfo, LIMITS.deviceInfo);
  if (message === null || subject === null || replyTo === null || deviceInfo === null) return null;
  if (!message) return null;
  if (replyTo && !/^[^@\s,;<>]+@[^@\s,;<>]+\.[^@\s,;<>]+$/.test(replyTo)) return null;

  var encoded = data.images || [];
  if (!Array.isArray(encoded) || encoded.length > LIMITS.images) return null;
  var images = [];
  for (var i = 0; i < encoded.length; i++) {
    if (typeof encoded[i] !== 'string' || encoded[i].length > LIMITS.imageBytes * 1.4) return null;
    var bytes;
    try {
      bytes = Utilities.base64Decode(encoded[i]);
    } catch (error) {
      return null;
    }
    // JPEG만 받는다 (FF D8로 시작). Apps Script의 바이트는 부호가 있다.
    if (bytes.length > LIMITS.imageBytes || (bytes[0] & 0xff) !== 0xff || (bytes[1] & 0xff) !== 0xd8) return null;
    images.push(Utilities.newBlob(bytes, 'image/jpeg', 'screenshot-' + (i + 1) + '.jpg'));
  }

  return {
    subject: subject.replace(/[\r\n]+/g, ' ') || '[ScreEn] 문의',
    message: message,
    replyTo: replyTo,
    deviceInfo: deviceInfo,
    images: images
  };
}

/** 없으면 빈 글, 글이 아니거나 [max]를 넘으면 null. */
function text_(value, max) {
  if (value === undefined || value === null) return '';
  if (typeof value !== 'string') return null;
  var trimmed = value.trim();
  return trimmed.length <= max ? trimmed : null;
}

/** 하루 한도 안이면 한 번 센다. */
function takeQuota_() {
  var lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    var properties = PropertiesService.getScriptProperties();
    var today = Utilities.formatDate(new Date(), 'Asia/Seoul', 'yyyy-MM-dd');
    var saved = (properties.getProperty('SENT') || '').split(':');
    var count = saved[0] === today ? Number(saved[1]) : 0;
    if (count >= LIMITS.perDay) return false;
    properties.setProperty('SENT', today + ':' + (count + 1));
    return true;
  } finally {
    lock.releaseLock();
  }
}

function answer_(error) {
  var body = error ? { ok: false, error: error } : { ok: true };
  return ContentService.createTextOutput(JSON.stringify(body)).setMimeType(ContentService.MimeType.JSON);
}
