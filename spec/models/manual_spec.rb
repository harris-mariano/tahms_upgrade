require 'rails_helper'

RSpec.describe Manual, type: :model do

  describe "Active Record Validations" do
    it { is_expected.to validate_presence_of :version }
    it { is_expected.to validate_inclusion_of(:active_flag).in_array([Manual::ACTIVE,Manual::INACTIVE]) }
  end

  describe "responsiveness" do
    let(:manual){FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))}
    subject{manual}

    it {should respond_to(:version)}
    it {should respond_to(:active_flag)}
    it {should respond_to(:en_filename)}
    it {should respond_to(:en_content_type)}
    it {should respond_to(:en_file_size)}
    it {should respond_to(:en_file_updated_at)}
    it {should respond_to(:en_file_data)}
    it {should respond_to(:ja_filename)}
    it {should respond_to(:ja_content_type)}
    it {should respond_to(:ja_file_size)}
    it {should respond_to(:ja_file_updated_at)}
    it {should respond_to(:ja_file_data)}
  end

  describe "instance methods" do
    describe "#save_file_data" do
      it "should add manual" do
        expect{FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))}.to change{Manual.count}.by(1)
      end

      it "should fill up english file data" do
        manual = FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))
        expect(manual.en_filename).to eq('pass.pdf')
        expect(manual.en_content_type).to eq('application/pdf')
      end

      it "should fill up japanese file data" do
        manual = FactoryGirl.build(:manual).save_file_data(:ja, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))
        expect(manual.ja_filename).to eq('pass.pdf')
        expect(manual.ja_content_type).to eq('application/pdf')
      end

      it "should set active flag to inactive" do
        manual = FactoryGirl.build(:manual, active_flag: nil).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))
        expect(manual.active_flag).to eq(Manual::INACTIVE)
      end

      it "should set active flag of other manuals to inactive" do
        FactoryGirl.build(:manual, active_flag: Manual::ACTIVE, version: '2').save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))

        manual = FactoryGirl.build(:manual, version: '3', active_flag: Manual::ACTIVE).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))
        expect(Manual.first.active_flag).to eq(Manual::INACTIVE)
      end

      it "file size exceeds limit" do
        manual = FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/file_size_too_big.pdf", 'application/pdf'))
        expect(manual).to eq(nil)
      end

      it "file size not pdf" do
        manual = FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/file_not_pdf.txt", 'text/plain'))
        expect(manual).to eq(nil)
      end
    end

    describe "delete manual" do
      before(:each) do
        FactoryGirl.build(:manual).save_file_data(:en, Rack::Test::UploadedFile.new("#{Rails.root}/spec/file_test/pass.pdf", 'application/pdf'))
        expect(Manual.count).to_not eq(0)
        @id = Manual.first.id
      end

      it "should delete manual" do
        Manual.first.destroy
        expect(Manual.exists?(@id)).to be false
      end
    end
  end
end
