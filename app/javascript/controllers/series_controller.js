import { Controller } from "@hotwired/stimulus"

// Stock-in screen: the code series decides the category (jewelry / watch /
// branded), whether it's consignment, and whether the supplier is fixed.
export default class extends Controller {
  static targets = ["select", "supplierPicker", "fixedSupplier", "receipt"]

  connect() { this.update() }

  update() {
    const opt = this.selectTarget.selectedOptions[0]
    const category = opt?.dataset.category || ""
    const supplier = opt?.dataset.supplier || ""
    const consignment = opt?.dataset.ownership === "consignment"

    this.supplierPickerTarget.hidden = !!supplier
    this.fixedSupplierTarget.hidden = !supplier
    this.fixedSupplierTarget.querySelector("[data-name]").textContent = supplier
    this.receiptTarget.hidden = !consignment

    this.element.querySelectorAll("[data-show-for]").forEach((el) => {
      const wanted = el.dataset.showFor.split(" ")
      el.hidden = category === "" ? false : !wanted.includes(category)
    })
  }
}
