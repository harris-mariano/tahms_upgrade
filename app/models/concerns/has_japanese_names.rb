module HasJapaneseNames
  extend ActiveSupport::Concern

  def name
    locale = I18n.locale
    if locale == :ja
      self.ja_name.blank? ? self.en_name : self.ja_name
    else
      self.en_name
    end
  end
end
