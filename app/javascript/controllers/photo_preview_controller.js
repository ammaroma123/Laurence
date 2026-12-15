import { Controller } from "@hotwired/stimulus"

// Shows the photos you picked (or took with the camera) before saving.
export default class extends Controller {
  static targets = ["input", "preview"]

  show() {
    this.previewTarget.innerHTML = ""
    Array.from(this.inputTarget.files).forEach((file) => {
      const img = document.createElement("img")
      img.src = URL.createObjectURL(file)
      img.className = "w-20 h-20 rounded-lg object-cover ring-1 ring-stone-200"
      this.previewTarget.appendChild(img)
    })
  }
}
