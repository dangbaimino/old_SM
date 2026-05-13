import { Application } from "@hotwired/stimulus"
import NestedForm from '@stimulus-components/rails-nested-form'
const application = Application.start()
application.register('nested-form', NestedForm) // <-- VÀ DÒNG NÀY
application.debug = false
window.Stimulus   = application

export { application }