# Rules:
#  - There is only 1 active manual (done through after save)
#  - files should be pdf
#  - version should be present
#  - file size should not exceed 10mb each
class Manual < ApplicationRecord
  include ActionView::Helpers::NumberHelper
  ACTIVE    = 1
  INACTIVE  = 0

  FILE_SIZE_MAX = 20_000_000
  CHUNK_SIZE    = 2.megabytes
  SIZE_CONVERT  = 1_000_000.to_f
  MAX_SIZE_MBTS = ActionController::Base.helpers.number_with_precision((FILE_SIZE_MAX/SIZE_CONVERT), precision: 2)

  ACCEPTED_MIME_TYPE = Mime::Type.lookup_by_extension(:pdf).to_s

  validates :active_flag, presence: true, inclusion: { in: [ACTIVE, INACTIVE]}
  validates :version, presence: true, uniqueness: true

  validate :file_should_be_pdf
  validate :file_should_not_exceed_limit

  before_validation :check_active_flag
  # before_validation :check_files
  after_save :verify_active_flag
  before_save :file_should_not_be_blank

  attr_accessor :en_file
  attr_accessor :ja_file

  def save_file_data(locale, file)
    unless file.blank?
      file.rewind

      self.send("#{locale}_filename=", sanitize_filename(file.original_filename))
      self.send("#{locale}_content_type=", file.content_type)
      self.send("#{locale}_file_data=", file.read)
      self.send("#{locale}_file_size=", File.size(file.tempfile))

      if self.valid?
        self.save!
        self.reload
      end
    end
  end

  I18n.available_locales.each do |locale|
    define_method "#{locale}_downloadable?".to_sym do
      target = self

      ["#{locale}_file_data", "#{locale}_file_size", "#{locale}_content_type"].all? do |method|
        target.send(method).present? rescue false
      end
    end

    define_method "remove_#{locale}_file!".to_sym do
      self.update_columns({
        "#{locale}_filename" => nil,
        "#{locale}_content_type" => nil,
        "#{locale}_file_data" => nil,
        "#{locale}_file_size" => nil
      })
      self.reload
    end
  end

  private
  def file_should_not_exceed_limit
    unit = I18n.t("number.human.storage_units.units.mb")

    errors.add(:en_file, I18n.t('messages.upload_exceeds_max', size: "#{MAX_SIZE_MBTS}#{unit}")) if self.en_file_size.present? && self.en_file_size > FILE_SIZE_MAX

    errors.add(:ja_file, I18n.t('messages.upload_exceeds_max', size: "#{MAX_SIZE_MBTS}#{unit}")) if self.ja_file_size.present? && self.ja_file_size > FILE_SIZE_MAX
  end

  def file_should_be_pdf
    unless self.en_filename.blank?
      errors.add(:en_file, I18n.t("messages.should_be_pdf")) unless self.en_content_type == ACCEPTED_MIME_TYPE
    end

    unless self.ja_filename.blank?
      errors.add(:ja_file, I18n.t("messages.should_be_pdf")) unless self.ja_content_type == ACCEPTED_MIME_TYPE
    end
  end

  def file_should_not_be_blank
    if self.en_filename.blank? && self.ja_filename.blank?
      errors.add(:manual, I18n.t("messages.should_be_uploaded"))
      return false
    end
    true
  end

  def check_active_flag
    self.active_flag = INACTIVE if self.active_flag.blank?
  end

  def verify_active_flag
    Manual.where.not(id: self.id).update_all(active_flag: INACTIVE) if self.active_flag == ACTIVE
  end

  def check_files
    if self.en_file
      self.en_file.rewind

      self.en_filename     = sanitize_filename(self.en_file.original_filename)
      self.en_content_type = self.en_file.content_type
    end

    if self.ja_file
      self.ja_file.rewind

      self.ja_filename     = sanitize_filename(self.ja_file.original_filename)
      self.ja_content_type = self.ja_file.content_type
    end
  end

  def sanitize_filename(filename)
    return File.basename(filename)
  end
end
