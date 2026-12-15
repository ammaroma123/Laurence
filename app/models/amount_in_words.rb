# Writes an amount in Qatari riyals out in words, in English and Arabic,
# for the "amount in words" line on invoices.
module AmountInWords
  EN_ONES = %w[zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen
               fifteen sixteen seventeen eighteen nineteen].freeze
  EN_TENS = %w[_ _ twenty thirty forty fifty sixty seventy eighty ninety].freeze
  EN_SCALES = [ [ 1_000_000_000, "billion" ], [ 1_000_000, "million" ], [ 1_000, "thousand" ] ].freeze

  AR_ONES = [ nil, "واحد", "اثنان", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة" ].freeze
  AR_TENS = [ nil, nil, "عشرون", "ثلاثون", "أربعون", "خمسون", "ستون", "سبعون", "ثمانون", "تسعون" ].freeze
  AR_HUNDREDS = [ nil, "مائة", "مائتان", "ثلاثمائة", "أربعمائة", "خمسمائة", "ستمائة", "سبعمائة", "ثمانمائة", "تسعمائة" ].freeze
  # one, two, 3-10, 11-99, otherwise
  AR_SCALES = [
    [ 1_000_000_000, %w[مليار ملياران مليارات ملياراً مليار] ],
    [ 1_000_000, %w[مليون مليونان ملايين مليوناً مليون] ],
    [ 1_000, %w[ألف ألفان آلاف ألفاً ألف] ]
  ].freeze

  module_function

  def split(amount)
    cents = (BigDecimal(amount.to_s).abs * 100).round.to_i
    cents.divmod(100)
  end

  def english(amount)
    riyals, dirhams = split(amount)
    text = "#{en(riyals)} Qatari #{riyals == 1 ? 'riyal' : 'riyals'}"
    text += " and #{en(dirhams)} #{dirhams == 1 ? 'dirham' : 'dirhams'}" if dirhams.positive?
    "#{text} only".upcase_first
  end

  def arabic(amount)
    riyals, dirhams = split(amount)
    text = "فقط #{riyals.zero? ? 'صفر' : ar(riyals)} ريال قطري"
    text += " و#{ar(dirhams)} درهم" if dirhams.positive?
    "#{text} لا غير"
  end

  def en(n)
    return EN_ONES[n] if n < 20
    return [ EN_TENS[n / 10], (EN_ONES[n % 10] if (n % 10).positive?) ].compact.join("-") if n < 100
    return [ "#{EN_ONES[n / 100]} hundred", (en(n % 100) if (n % 100).positive?) ].compact.join(" ") if n < 1000

    EN_SCALES.each do |size, word|
      next if n < size
      rest = n % size
      return [ "#{en(n / size)} #{word}", (en(rest) if rest.positive?) ].compact.join(" ")
    end
  end

  def ar(n)
    AR_SCALES.each do |size, words|
      next if n < size
      count, rest = n.divmod(size)
      head = case count
      when 1 then words[0]
      when 2 then words[1]
      else
        case count % 100
        when 3..10 then "#{ar(count)} #{words[2]}"
        when 11..99 then "#{ar(count)} #{words[3]}"
        else "#{ar(count)} #{words[4]}"
        end
      end
      return [ head, (ar(rest) if rest.positive?) ].compact.join(" و")
    end
    hundreds, r = n.divmod(100)
    [ AR_HUNDREDS[hundreds], (ar_small(r) if r.positive?) ].compact.join(" و")
  end

  def ar_small(r)
    return AR_ONES[r] if r < 10
    return "عشرة" if r == 10
    return "أحد عشر" if r == 11
    return "اثنا عشر" if r == 12
    return "#{AR_ONES[r - 10]} عشر" if r < 20
    units, tens = r % 10, r / 10
    units.zero? ? AR_TENS[tens] : "#{AR_ONES[units]} و#{AR_TENS[tens]}"
  end
end
