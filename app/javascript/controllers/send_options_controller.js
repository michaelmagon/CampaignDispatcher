import { Controller } from "@hotwired/stimulus"

// Turns the "Send campaign" button into a small menu offering "Send now" and
// "Schedule for later". Choosing "Schedule for later" reveals the schedule form.
export default class extends Controller {
  static targets = ["menu", "schedule"]

  toggle() {
    this.menuTarget.classList.toggle("hidden")
  }

  scheduleLater() {
    this.menuTarget.classList.add("hidden")
    this.scheduleTarget.classList.remove("hidden")
    this.scheduleTarget.querySelector('input[type="datetime-local"]')?.focus()
  }

  // Close the menu when clicking anywhere outside the controller.
  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.menuTarget.classList.add("hidden")
    }
  }
}
