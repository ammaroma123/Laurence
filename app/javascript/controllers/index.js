import { application } from "./application"

import CustomerPickerController from "./customer_picker_controller"
import ItemPickerController from "./item_picker_controller"
import NestedRowsController from "./nested_rows_controller"
import PhotoPreviewController from "./photo_preview_controller"
import SeriesController from "./series_controller"

application.register("customer-picker", CustomerPickerController)
application.register("item-picker", ItemPickerController)
application.register("nested-rows", NestedRowsController)
application.register("photo-preview", PhotoPreviewController)
application.register("series", SeriesController)
