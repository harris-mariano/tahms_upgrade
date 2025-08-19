require 'rails_helper'

describe Company, :type => :model do
  let(:company) { FactoryGirl.create(:company) }

  describe "Active Record Associations" do
    it { is_expected.to have_many :games }
  end

  describe "Validations" do
    it { expect(company).to validate_presence_of :name }
    it { expect(company).to validate_uniqueness_of :name }
  end

  describe "Responsiveness" do
    it { should respond_to(:games) }
    it { should respond_to(:name) }
  end

  describe "delete company" do
    let(:company) { FactoryGirl.create(:company) }
    subject{company}

    before(:each) do
      @id = company.id
      expect(Company.exists?(@id)).to be true
    end

    it "should delete company" do
      Company.destroy(@id)
      expect(Company.exists?(@id)).to be false
    end
  end

end
