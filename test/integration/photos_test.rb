require "test_helper"

# Guards against image variants silently breaking (e.g. a missing ruby-vips gem).
class PhotosTest < ActionDispatch::IntegrationTest
  test "photo thumbnails can be generated" do
    blob = ActiveStorage::Blob.create_and_upload!(io: file_fixture("watch.jpg").open, filename: "watch.jpg")
    variant = blob.variant(resize_to_fill: [ 80, 80 ]).processed
    assert variant.key.present?
  end
end
