import { Controller } from "@hotwired/stimulus"

// "Add another watch" on the Buy screen.
export default class extends Controller {
  static targets = ["template", "container"]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.containerTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(e) {
    e.currentTarget.closest("[data-nested-row]").remove()
  }
}
