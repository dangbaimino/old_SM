import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  // Thêm 2 target mới: textResult và imageResult
  static targets = ["productCodeInput", "textResult", "imageResult"]

  checkCode(event) {
    event.preventDefault()
    console.log("Horn order line check button clicked!")
    // Luôn xóa kết quả cũ trước mỗi lần check
    this.textResultTarget.innerHTML = ""
    this.imageResultTarget.innerHTML = ""

    const code = this.productCodeInputTarget.value
    if (code === "") return
    
    const url = `/horn_products/lookup?code=${encodeURIComponent(code)}`

    fetch(url, { headers: { "Accept": "application/json" } })
      .then(response => {
        if (!response.ok) { throw new Error('Product not found') }
        return response.json()
      })
      .then(data => {
        // --- LOGIC MỚI ---
        if (data.found) {
          // Kiểm tra nếu có image_url
          if (data.image_url) {
            // Hiển thị ảnh vào target ảnh
            this.imageResultTarget.innerHTML = `<img src="${data.image_url}" class="img-fluid rounded border p-1" style="max-height: 150px;" />`
          } else {
            // Nếu không, hiển thị text vào target text
            this.imageResultTarget.innerHTML = `<div class="text-success fw-bold">Mã sản phẩm đúng</div>`
          }
        }
      })
      .catch(error => {
        // Hiển thị lỗi không tìm thấy vào target text
        this.textResultTarget.innerHTML = `<div class="text-danger">Không tìm thấy sản phẩm.</div>`
        console.error("Lookup Error:", error)
      })
  }
  
  remove(event) {
    // ... code xóa dòng giữ nguyên ...
    event.preventDefault()
    this.element.querySelector("input[name*='_destroy']").value = '1'
    this.element.style.display = 'none'
  }
}