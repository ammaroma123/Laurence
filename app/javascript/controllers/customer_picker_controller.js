import { Controller } from "@hotwired/stimulus"

// Type a name or phone: matching customers appear. Pick one, or choose
// "Add new" and the same screen asks only for name + phone.
export default class extends Controller {
  static targets = ["query", "results", "id", "chosen", "chosenLabel", "search", "newFields", "newName", "newPhone"]
  static values = { url: String }

  connect() {
    this.timer = null
    if (this.idTarget.value) this.showChosen(this.chosenLabelTarget.textContent)
    else if (this.newNameTarget.value) this.showNew()
  }

  search() {
    clearTimeout(this.timer)
    const q = this.queryTarget.value.trim()
    if (q.length < 1) { this.resultsTarget.innerHTML = ""; this.resultsTarget.hidden = true; return }
    this.timer = setTimeout(() => this.fetch(q), 180)
  }

  async fetch(q) {
    const res = await fetch(`${this.urlValue}?q=${encodeURIComponent(q)}`, { headers: { Accept: "application/json" } })
    const rows = await res.json()
    const esc = (s) => (s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]))
    const items = rows.map((c) =>
      `<button type="button" class="w-full text-left px-4 py-2.5 hover:bg-stone-50" data-action="customer-picker#pick" data-id="${c.id}" data-label="${esc(c.label)}">
        <div class="font-medium">${esc(c.name)}</div><div class="text-xs text-stone-500">${esc(c.phone || "")}</div></button>`)
    items.push(`<button type="button" class="w-full text-left px-4 py-2.5 hover:bg-brand-50 text-brand-700 font-semibold" data-action="customer-picker#addNew">+ Add new customer "${esc(q)}"</button>`)
    this.resultsTarget.innerHTML = items.join("")
    this.resultsTarget.hidden = false
  }

  pick(e) {
    const btn = e.currentTarget
    this.idTarget.value = btn.dataset.id
    this.newNameTarget.value = ""
    this.newPhoneTarget.value = ""
    this.showChosen(btn.dataset.label)
  }

  addNew() {
    const q = this.queryTarget.value.trim()
    this.idTarget.value = ""
    if (/^[\d+\s-]+$/.test(q)) { this.newPhoneTarget.value = q } else { this.newNameTarget.value = q }
    this.showNew()
    ;(this.newNameTarget.value ? this.newPhoneTarget : this.newNameTarget).focus()
  }

  showChosen(label) {
    this.chosenLabelTarget.textContent = label
    this.chosenTarget.hidden = false
    this.searchTarget.hidden = true
    this.newFieldsTarget.hidden = true
    this.resultsTarget.hidden = true
  }

  showNew() {
    this.newFieldsTarget.hidden = false
    this.searchTarget.hidden = true
    this.chosenTarget.hidden = true
    this.resultsTarget.hidden = true
  }

  clear() {
    this.idTarget.value = ""
    this.newNameTarget.value = ""
    this.newPhoneTarget.value = ""
    this.queryTarget.value = ""
    this.chosenTarget.hidden = true
    this.newFieldsTarget.hidden = true
    this.searchTarget.hidden = false
    this.queryTarget.focus()
  }
}
