module ApplicationHelper
  def qar(amount)
    return "—" if amount.nil?
    "#{number_with_delimiter(format('%.2f', amount))} QAR"
  end

  STATUS_LABELS = { "in_stock" => "IN · In stock", "reserved" => "IN · Reserved", "sold" => "S · Sold",
                    "returned_to_supplier" => "RS · Returned", "out_for_repair" => "R · Repair" }.freeze

  def status_badge(status)
    tag.span(STATUS_LABELS.fetch(status.to_s, status.to_s.humanize), class: "badge-#{status}")
  end

  # Cost is confidential (manual): only the owner sees it.
  def show_cost? = current_user&.owner?

  def location_options = Shop::LOCATIONS

  def series_options
    Shop::SERIES.map do |code, info|
      [ "#{code} · #{info[:name]}", code, { data: { category: info[:category], ownership: info[:ownership],
                                                     supplier: Shop::SUPPLIERS[info[:supplier_code]] } } ]
    end
  end

  def item_thumb(item, size: 64, klass: "")
    if item.photos.attached?
      image_tag item.photos.first.variant(resize_to_fill: [ size * 2, size * 2 ]), class: "rounded-lg object-cover #{klass}", style: "width:#{size}px;height:#{size}px", alt: item.title
    else
      tag.div((item.brand.presence || item.jewelry_type).to_s.first(2).upcase, class: "rounded-lg bg-zinc-100 flex items-center justify-center text-xs font-semibold tracking-wider text-zinc-400 #{klass}", style: "width:#{size}px;height:#{size}px")
    end
  end

  def side_link(label, path)
    active = path == root_path ? current_page?(path) : request.path.start_with?(path)
    link_to label, path, class: "px-3 py-2 rounded-md font-medium #{active ? 'bg-white text-ink ring-1 ring-zinc-200' : 'text-zinc-600 hover:text-ink hover:bg-white'}"
  end

  def nav_link(label, path)
    active = path == root_path ? current_page?(path) : request.path.start_with?(path)
    link_to label, path, class: "px-3 py-1.5 rounded-md text-sm font-medium #{active ? 'text-ink bg-zinc-100' : 'text-zinc-500 hover:text-ink'}"
  end

  def payment_options
    Purchase::PAYMENT_METHODS.map { |m| [ m.humanize, m ] }
  end
end
