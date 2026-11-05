import { Turbo } from "@hotwired/turbo-rails";
import "bootstrap";
import "./phone_mask.js";
import "./controllers/index.js";

Turbo.session.drive = false;
