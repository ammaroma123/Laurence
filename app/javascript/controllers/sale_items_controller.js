import { Controller } from "@hotwired/stimulus"

// Sell screen: several pieces on one invoice. Search the stock, add a piece as
// a new row (nothing typed so far is lost), remove a row, and keep a running total.
export default class extends Controller {
  static targets = ["list", "row", "price", "query", "results", "total", "totalRow", "count", "split"]
  static values = { url: String, rowUrl: String, max: Number }

  connect() { this.timer = null; this.rows = []; this.sum() }

  chosenIds() { return this.rowTargets.map((r) => r.dataset.itemId) }

  search() {
    clearTimeout(this.timer)
    const q = this.queryTarget.value.trim()
    if (!q) { this.resultsTarget.hidden = true; return }
    this.timer = setTimeout(() => this.fetch(q), 180)
  }

  async fetch(q) {
    const res = await fetch(`${this.urlValue}?q=${encodeURIComponent(q)}`, { headers: { Accept: "application/json" } })
    const chosen = this.chosenIds()
    this.rows = (await res.json()).filter((w) => !w.other_store && !chosen.includes(String(w.id)))
    const esc = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]))
    // A typed exact code is added straight away.
    const exact = this.rows.find((w) => w.code && w.code.toUpperCase() === q.toUpperCase())
    if (exact) return this.add(exact.id)
    this.resultsTarget.hidden = false
    if (this.rows.length === 0) { this.resultsTarget.innerHTML = `<p class="p-4 text-sm text-zinc-500">No other items in stock match "${esc(q)}".</p>`; return }
    this.resultsTarget.innerHTML = this.rows.map((w) => `
      <button type="button" data-action="sale-items#pick" data-id="${w.id}" class="w-full flex items-center gap-3 px-4 py-3 text-left hover:bg-zinc-50">
        ${w.photo ? `<img src="${w.photo}" class="w-10 h-10 rounded-lg object-cover">` : `<div class="w-10 h-10 rounded-lg bg-zinc-100 flex items-center justify-center text-xs font-semibold tracking-wider text-zinc-400">${esc((w.title || "").slice(0, 2).toUpperCase())}</div>`}
        <div class="flex-1 min-w-0"><div class="font-medium truncate">${esc(w.title)}</div>
        <div class="text-xs text-zinc-500">${esc(w.code)}${w.supplier ? " · from " + esc(w.supplier) : ""}${w.reference_number ? " · Ref " + esc(w.reference_number) : ""}</div></div>
      </button>`).join("")
  }

  pick(e) { this.add(e.currentTarget.dataset.id) }

  first(e) {
    e.preventDefault() // Enter must not send the whole sale
    if (this.rows.length) this.add(this.rows[0].id)
  }

  async add(id) {
    if (this.chosenIds().includes(String(id))) return
    const res = await fetch(`${this.rowUrlValue}?item_id=${id}`, { headers: { Accept: "text/html" } })
    if (!res.ok) return
    this.listTarget.insertAdjacentHTML("beforeend", await res.text())
    this.queryTarget.value = ""
    this.resultsTarget.hidden = true
    this.rows = []
    this.sum()
    const prices = this.priceTargets
    prices[prices.length - 1].focus()
  }

  remove(e) {
    if (this.rowTargets.length === 1) { window.location.href = window.location.pathname; return } // back to picking the item
    e.currentTarget.closest("[data-sale-items-target=row]").remove()
    this.sum()
  }

  sum() {
    const total = this.priceTargets.reduce((t, i) => t + (parseFloat(i.value.replace(/,/g, "")) || 0), 0)
    this.totalTarget.textContent = total.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })
    const n = this.rowTargets.length
    this.countTarget.textContent = n > 1 ? `${n} pieces` : ""
    this.totalRowTarget.hidden = n < 2
    // More pieces than one invoice holds: say how they will be split.
    const max = this.maxValue
    this.splitTarget.hidden = !(max > 0 && n > max)
    if (max > 0 && n > max) {
      const parts = []
      for (let left = n; left > 0; left -= max) parts.push(Math.min(left, max))
      this.splitTarget.textContent = `One invoice holds ${max} pieces. These ${n} pieces will make ${parts.length} invoices (${parts.join(" + ")}), in the order shown here.`
    }
  }
}
