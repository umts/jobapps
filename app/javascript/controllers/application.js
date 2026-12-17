import { Application } from "@hotwired/stimulus";
import Remove from "@umts/stimulus/remove";
import Template from "@umts/stimulus/template";
import TomSelect from "@umts/stimulus/tom-select";

const application = Application.start();
application.register("remove", Remove);
application.register("template", Template);
application.register("tom-select", TomSelect);

// Configure Stimulus development experience
application.debug = false;
window.Stimulus = application;

export { application };
