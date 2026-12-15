import { Controller } from "@hotwired/stimulus"

// Sell screen: search the stock, pick a watch. The card shows who you bought
// it from and fills the asking price.
export default class extends Controller {
  static targets = ["query", "results", "id", "card", "search", "price"]
  static values = { url: String }

  connect() {
    this.timer = null
    if (!this.idTarget.value) this.fetch("")
  }

  search() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.fetch(this.queryTarget.value.trim()), 180)
  }

  async fetch(q) {
    const res = await fetch(`${this.urlValue}?q=${encodeURIComponent(q)}`, { headers: { Accept: "application/json" } })
    this.rows = await res.json()
    const esc = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]))
    if (this.rows.length === 0) {
      this.resultsTarget.innerHTML = `<p class="p-4 text-sm text-stone-500">No watches in stock match "${esc(q)}".</p>`
      return
    }
    this.resultsTarget.innerHTML = this.rows.map((w, i) => `
      <button type="button" data-action="watch-picker#pick" data-index="${i}" class="w-full flex items-center gap-3 px-4 py-3 text-left hover:bg-stone-50">
        ${w.photo ? `<img src="${w.photo}" class="w-12 h-12 rounded-lg object-cover">` : `<div class="w-12 h-12 rounded-lg bg-stone-100 flex items-center justify-center text-xs font-semibold tracking-wider text-stone-400">${esc((w.title || "").slice(0, 2).toUpperCase())}</div>`}
        <div class="flex-1 min-w-0"><div class="font-medium truncate">${esc(w.title)}</div>
        <div class="text-xs text-stone-500">${esc(w.code)}${w.reference_number ? " · Ref " + esc(w.reference_number) : ""}${w.serial_number ? " · S/N " + esc(w.serial_number) : ""}</div></div>
        <div class="text-sm font-semibold">${w.asking_price ? Number(w.asking_price).toLocaleString() + " QAR" : ""}</div>
      </button>`).join("")
  }

  pick(e) {
    const w = this.rows[Number(e.currentTarget.dataset.index)]
    const params = new URLSearchParams(window.location.search)
    params.set("watch_id", w.id)
    window.location.search = params.toString()
  }

  change() {
    const params = new URLSearchParams(window.location.search)
    params.delete("watch_id")
    window.location.search = params.toString()
  }
}
