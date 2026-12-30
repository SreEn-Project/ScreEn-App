package android.graphics

/** JVM 테스트용 대역. android.jar의 Rect는 껍데기라 상자가 있는 블록으로 묶기를 시험할 수 없다. 테스트에서만 쓰인다. */
class Rect(@JvmField var left: Int, @JvmField var top: Int, @JvmField var right: Int, @JvmField var bottom: Int) {
    constructor() : this(0, 0, 0, 0)

    fun width() = right - left
    fun height() = bottom - top
    override fun equals(other: Any?) = other is Rect && left == other.left && top == other.top && right == other.right && bottom == other.bottom
    override fun hashCode() = ((left * 31 + top) * 31 + right) * 31 + bottom
    override fun toString() = "Rect($left, $top - $right, $bottom)"
}
