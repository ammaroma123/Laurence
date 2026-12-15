import { Controller } from "@hotwired/stimulus"

// Sell screen: search the stock, pick an item. The card shows who you bought
// it from and fills the asking price.
export default class extends Controller {
  static targets = ["query", "results", "id", "card", "search", "price"]
  static values = { url: String, sellUrl: String }

  connect() {
    this.timer = null
    if (this.sellUrlValue) return // home page: only search once they type
    if (!this.idTarget.value) this.fetch(this.hasQueryTarget ? this.queryTarget.value.trim() : "")
  }

  search() {
    clearTimeout(this.timer)
    const q = this.queryTarget.value.trim()
    if (this.sellUrlValue && !q) { this.resultsTarget.innerHTML = ""; this.resultsTarget.hidden = true; return }
    this.timer = setTimeout(() => this.fetch(q), 180)
  }

  async fetch(q) {
    const res = await fetch(`${this.urlValue}?q=${encodeURIComponent(q)}`, { headers: { Accept: "application/json" } })
    this.rows = await res.json()
    if (this.sellUrlValue) this.resultsTarget.hidden = false
    // A typed exact code goes straight to the sale, no extra click.
    const exact = this.rows.find((w) => q && w.code && w.code.toUpperCase() === q.toUpperCase())
    if (exact) { this.rows = [exact]; return this.pick({ currentTarget: { dataset: { index: 0 } } }) }
    const esc = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]))
    if (this.rows.length === 0) {
      this.resultsTarget.innerHTML = `<p class="p-4 text-sm text-zinc-500">No items in stock match "${esc(q)}".</p>`
      return
    }
    this.resultsTarget.innerHTML = this.rows.map((w, i) => `
      <button type="button" data-action="item-picker#pick" data-index="${i}" class="w-full flex items-center gap-3 px-4 py-3 text-left ${w.outside ? "bg-amber-50 hover:bg-amber-100" : "hover:bg-zinc-50"}">
        ${w.photo ? `<img src="${w.photo}" class="w-12 h-12 rounded-lg object-cover">` : `<div class="w-12 h-12 rounded-lg bg-zinc-100 flex items-center justify-center text-xs font-semibold tracking-wider text-zinc-400">${esc((w.title || "").slice(0, 2).toUpperCase())}</div>`}
        <div class="flex-1 min-w-0"><div class="font-medium truncate">${esc(w.title)}</div>
        <div class="text-xs text-zinc-500">${esc(w.code)}${w.supplier ? " · from " + esc(w.supplier) : ""}${w.sold_before ? ' · <span class="text-rose-700 font-medium">Sold before</span>' : ""}${w.reference_number ? " · Ref " + esc(w.reference_number) : ""}${w.serial_number ? " · S/N " + esc(w.serial_number) : ""}</div>
        ${(w.whereabouts || w.other_store) ? `<div class="text-xs font-medium text-brand-700 mt-0.5">${w.other_store ? esc(w.store) + " · " : ""}${esc(w.whereabouts || "")}</div>` : ""}</div>
        <div class="text-sm font-semibold">${w.asking_price ? Number(w.asking_price).toLocaleString() + " " + (w.currency || "QAR") : ""}</div>
      </button>`).join("")
  }

  pick(e) {
    const w = this.rows[Number(e.currentTarget.dataset.index)]
    if (w.other_store) { window.location.href = `/items/${w.id}`; return } // opens it and switches shop
    if (this.sellUrlValue) { window.location.href = `${this.sellUrlValue}?item_id=${w.id}`; return }
    const params = new URLSearchParams(window.location.search)
    params.set("item_id", w.id)
    window.location.search = params.toString()
  }

  // Enter on the home page: open the first match.
  submit(e) {
    e.preventDefault()
    if (this.rows && this.rows.length) this.pick({ currentTarget: { dataset: { index: 0 } } })
  }

  change() {
    const params = new URLSearchParams(window.location.search)
    params.delete("item_id")
    window.location.search = params.toString()
  }
}
