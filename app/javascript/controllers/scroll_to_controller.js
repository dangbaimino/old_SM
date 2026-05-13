import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Hiện các nút bấm khi người dùng bắt đầu cuộn trang
    window.addEventListener('scroll', this.toggleButtons.bind(this))
  }
  
  disconnect() {
    window.removeEventListener('scroll', this.toggleButtons.bind(this))
  }
  
  // Action để cuộn lên đầu trang
  top() {
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }
  
  // Action để cuộn xuống cuối trang
  bottom() {
    window.scrollTo({ top: document.body.scrollHeight, behavior: 'smooth' })
  }

  // Ẩn/hiện các nút bấm
  toggleButtons() {
    if (window.scrollY > 200) {
      this.element.classList.remove('d-none')
    } else {
      this.element.classList.add('d-none')
    }
  }
}