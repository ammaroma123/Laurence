import { application } from "./application"

import CustomerPickerController from "./customer_picker_controller"
import WatchPickerController from "./watch_picker_controller"
import NestedRowsController from "./nested_rows_controller"
import PhotoPreviewController from "./photo_preview_controller"

application.register("customer-picker", CustomerPickerController)
application.register("watch-picker", WatchPickerController)
application.register("nested-rows", NestedRowsController)
application.register("photo-preview", PhotoPreviewController)
