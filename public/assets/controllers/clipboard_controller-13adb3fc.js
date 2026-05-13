import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { text: String }

  copy(event) {
    event.preventDefault()

    // Nếu API hiện đại có sẵn, hãy dùng nó
    if (navigator.clipboard) {
      navigator.clipboard.writeText(this.textValue).then(() => {
        this.showFeedback()
      })
    } else {
      // Nếu không, dùng phương thức cũ
      this.fallbackCopy()
    }
  }

  // Phương thức cũ, hoạt động trên cả HTTP
  fallbackCopy() {
    const tempInput = document.createElement("textarea")
    tempInput.value = this.textValue
    document.body.appendChild(tempInput)
    tempInput.select()
    try {
      document.execCommand("copy")
      this.showFeedback()
    } catch (err) {
      console.error("Fallback: Không thể copy", err)
    }
    document.body.removeChild(tempInput)
  }

  // Hiển thị thông báo đã copy
  showFeedback() {
    const originalText = this.element.innerHTML
    this.element.innerHTML = "Đã sao chép!"
    setTimeout(() => {
      this.element.innerHTML = originalText
    }, 1500)
  }
}