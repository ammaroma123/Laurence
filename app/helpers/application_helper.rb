module ApplicationHelper
  def qar(amount)
    return "—" if amount.nil?
    "#{number_with_delimiter(format('%.2f', amount))} QAR"
  end

  def status_badge(status)
    tag.span(status.to_s.humanize, class: "badge-#{status}")
  end

  def watch_thumb(watch, size: 64, klass: "")
    if watch.photos.attached?
      image_tag watch.photos.first.variant(resize_to_fill: [ size * 2, size * 2 ]), class: "rounded-lg object-cover #{klass}", style: "width:#{size}px;height:#{size}px", alt: watch.title
    else
      tag.div(watch.brand.to_s.first(2).upcase, class: "rounded-lg bg-stone-100 flex items-center justify-center text-xs font-semibold tracking-wider text-stone-400 #{klass}", style: "width:#{size}px;height:#{size}px")
    end
  end

  def nav_link(label, path)
    active = current_page?(path) || (path != root_path && request.path.start_with?(path))
    link_to label, path, class: "px-3 py-2 rounded-lg text-sm font-medium #{active ? 'bg-white/10 text-white' : 'text-stone-300 hover:text-white hover:bg-white/5'}"
  end

  def payment_options
    Purchase::PAYMENT_METHODS.map { |m| [ m.humanize, m ] }
  end
end
