module ApplicationHelper
  QAR_PER_USD = BigDecimal("3.65") # the riyal is pegged to the dollar

  # The QAR / USD switch: when USD is on, every price on screen is shown in USD
  # (converted through QAR with each city's rate). Printed invoices stay as sold.
  def show_usd? = session[:display_currency] == "USD"

  def money(amount, currency = "QAR")
    return "—" if amount.nil?
    if show_usd? && currency != "USD"
      amount = to_qar(amount, currency) / QAR_PER_USD
      currency = "USD"
    end
    "#{number_with_delimiter(format('%.2f', amount))} #{currency}"
  end

  def to_qar(amount, currency)
    return amount.to_d if currency == "QAR"
    return amount.to_d * QAR_PER_USD if currency == "USD"
    rate = (@rates ||= Branch.group(:currency).maximum(:rate_to_qar))[currency] || 1
    amount.to_d * rate
  end

  # Exact QAR, never converted (invoices, receipts).
  def qar_exact(amount)
    return "—" if amount.nil?
    "#{number_with_delimiter(format('%.2f', amount))} QAR"
  end

  # Pieces, selling value and cost of a holder and everyone under them.
  def rolled_worth(holder, worth)
    holder.descendant_ids.map { |id| worth[id] || [ 0, 0, 0 ] }.transpose.map(&:sum)
  end

  # One picker for city + person: "Dubai", "Dubai · Naji", "Dubai · Naji → Ali".
  def whereabouts_options(store, selected = nil)
    groups = store.branches.includes(holders: :parent).map do |b|
      [ b.name, [ [ "#{b.name}, not with anyone", "#{b.id}:" ] ] +
                b.holders.sort_by { |h| h.path.map(&:name) }.map { |h| [ "#{b.name} · #{h.path.map(&:name).join(' → ')}", "#{b.id}:#{h.id}" ] } ]
    end
    grouped_options_for_select(groups, selected)
  end

  def show_whereabouts?(store) = store.branches.size > 1 || Holder.joins(:branch).where(branches: { store_id: store.id }).exists?

  # The Stores page (cities and who holds stock). The owner always has it, so a first city can be added.
  def show_stores_page?(store) = current_user&.may?(:stores)

  # Row colours Ammar asked for: sold = red, in stock outside the home city = yellow.
  def item_tone(item)
    return "bg-rose-50/80 hover:bg-rose-100/70" if item.sold?
    return "bg-amber-50/90 hover:bg-amber-100/70" if item.outside_home? && Item::AVAILABLE.include?(item.status)
    "hover:bg-zinc-900/[.03]"
  end

  def item_tags(item)
    tags = []
    tags << tag.span("Sold before", class: "badge bg-rose-100 text-rose-700") if item.sold_before?
    tags << tag.span("Outside #{item.store.default_branch&.name}", class: "badge bg-amber-100 text-amber-800") if item.outside_home? && Item::AVAILABLE.include?(item.status)
    safe_join(tags, " ")
  end

  def qar(amount) = money(amount, "QAR")

  STATUS_LABELS = { "in_stock" => "IN · In stock", "reserved" => "IN · Reserved", "sold" => "S · Sold",
                    "returned_to_supplier" => "RS · Returned", "out_for_repair" => "R · Repair", "bank" => "Waiting for bank" }.freeze

  def status_badge(status)
    tag.span(STATUS_LABELS.fetch(status.to_s, status.to_s.humanize), class: "badge-#{status}")
  end

  # Cost is confidential (manual): only the owner sees it.
  # Links and buttons to something this login can't use are simply not drawn.
  def link_to(name = nil, options = nil, html_options = nil, &block)
    target = block ? name : options
    method = ((block ? options : html_options) || {}).then { |h| h.is_a?(Hash) ? (h.dig(:data, :turbo_method) || h[:method]) : nil } || :get
    may_reach?(target, method) ? super : "".html_safe
  end

  def button_to(name = nil, options = nil, html_options = nil, &block)
    target = block ? name : options
    method = ((block ? options : html_options) || {}).then { |h| h.is_a?(Hash) ? h[:method] : nil } || :post
    may_reach?(target, method) ? super : "".html_safe
  end

  def may_reach?(target, method = :get)
    return true unless current_user && target
    path = target.is_a?(String) ? target : url_for(target)
    return true unless path.start_with?("/")
    route = Rails.application.routes.recognize_path(path.split("?").first, method: method.to_s.upcase)
    current_user.may?(Access.permission_for(route[:controller], route[:action]))
  rescue ActionController::RoutingError, ArgumentError, NoMethodError
    true
  end

  def may?(permission) = current_user&.may?(permission)

  def show_cost? = current_user&.may?(:costs)

  # Shelf-map stores pick from the map; others get the places already in use.
  def location_options
    return Shop::LOCATIONS if current_store&.uses_shelf_map
    Item.where.not(location: nil).distinct.order(:location).pluck(:location)
  end

  def series_options
    current_store.code_series.includes(:supplier).map do |cs|
      [ cs.label, cs.code, { data: { category: cs.category, ownership: cs.ownership, supplier: cs.supplier&.name } } ]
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
    link_to label, path, class: active ? "side-link-on" : "side-link"
  end

  def nav_link(label, path)
    active = path == root_path ? current_page?(path) : request.path.start_with?(path)
    link_to label, path, class: "px-3 py-1.5 rounded-md text-sm font-medium #{active ? 'text-ink bg-zinc-100' : 'text-zinc-500 hover:text-ink'}"
  end

  def payment_options
    Purchase::PAYMENT_METHODS.map { |m| [ m.humanize, m ] }
  end
end
