import { Controller } from "@hotwired/stimulus";
import { Sortable } from "sortablejs";

export default class extends Controller {
  connect() {
    this.sortable = Sortable.create(this.element, { handle: ".sortable-handle", animation: 150 });
  }

  disconnect() {
    this.sortable.destroy();
  }
}
