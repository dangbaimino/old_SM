import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["parent", "child", "hiddenInput"]
  connect() {
    this.update()
  }
  checkAll() {
    this.childTargets.forEach(checkbox => {
      checkbox.checked = true
    })
    this.update()
  }
  uncheckAll() {
    this.childTargets.forEach(checkbox => {
      checkbox.checked = false
    })
    this.update()
  }
  
  toggleChildren() {
    if (this.parentTarget.checked) {
      this.checkAll()
    } else {
      this.uncheckAll()
    }
  }

  update() {
    // 1. Cập nhật checkbox cha: chỉ được check khi tất cả con được check
    if (this.hasParentTarget) {
      this.parentTarget.checked = this.childTargets.every(c => c.checked)
    }

    // 2. Lấy danh sách ID của các checkbox con đã được chọn
    const selectedIds = this.childTargets
                          .filter(c => c.checked)
                          .map(c => c.value)
    
    // 3. Cập nhật giá trị cho ô input ẩn, nối các ID bằng dấu phẩy
    this.hiddenInputTarget.value = selectedIds.join(',')
  }
}