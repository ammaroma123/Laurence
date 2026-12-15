require "test_helper"

class AmountInWordsTest < ActiveSupport::TestCase
  test "english" do
    assert_equal "Fifty-one thousand five hundred Qatari riyals only", AmountInWords.english(51_500)
    assert_equal "One Qatari riyal and fifty dirhams only", AmountInWords.english("1.50")
    assert_equal "One million two hundred thousand seven Qatari riyals only", AmountInWords.english(1_200_007)
  end

  test "arabic" do
    assert_equal "فقط واحد وخمسون ألفاً وخمسمائة ريال قطري لا غير", AmountInWords.arabic(51_500)
    assert_equal "فقط ثلاثة آلاف ريال قطري لا غير", AmountInWords.arabic(3000)
    assert_equal "فقط ألفان وخمسة وعشرون ريال قطري لا غير", AmountInWords.arabic(2025)
    assert_equal "فقط مائة ألف ريال قطري لا غير", AmountInWords.arabic(100_000)
  end
end
