require 'rails_helper'

RSpec.describe HumanCost, type: :model do
  let(:human_cost){ FactoryGirl.create(:human_cost) }
  subject{ human_cost }

  describe "Active Record Associations" do
    it { is_expected.to belong_to :branch }
    it { is_expected.to validate_presence_of :branch }
    it { is_expected.to validate_presence_of(:year) }
    it { is_expected.to validate_presence_of(:month) }
    it { is_expected.to validate_numericality_of(:year).is_greater_than_or_equal_to(1900) }
    it { is_expected.to validate_numericality_of(:cost).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:cost).is_less_than(10_000_000_000) }
    it { is_expected.to validate_inclusion_of(:year).in_range(1900..Date.current.year) }
    it { is_expected.to validate_inclusion_of(:month).in_array(Date::MONTHNAMES.compact) }
  end

  describe "responsiveness" do
    it {should respond_to(:id)}
    it {should respond_to(:month)}
    it {should respond_to(:year)}
    it {should respond_to(:cost)}
    it {should respond_to(:branch)}
    it {should respond_to(:year_enum)}
    it {should respond_to(:month_enum)}
  end

  describe "instance methods" do
    before(:each) do
      @id = human_cost.id
      expect(HumanCost.exists?(@id)).to be true
    end

    describe "#year_enum" do
      it "returns a 2d array of years" do
        expect(human_cost.year_enum).to be_a(Array)
        human_cost.year_enum.each { |item| expect(item).to be_a(Array)}
        expect(human_cost.year_enum.first).to eq([1900,1900])
      end
    end

    describe "#month_enum" do
      it "returns a 2d array of month names" do
        expect(human_cost.month_enum).to be_a(Array)
        human_cost.month_enum.each { |item| expect(item).to be_a(Array)}
        expect(human_cost.month_enum.first).to eq(["January","January"])
      end
    end
  end

  describe "private methods" do
    describe "#month_and_year_of_branch_uniqueness" do
      before(:each) do
        @branch = human_cost.branch
      end

      it "should not be valid" do
        failedItem = FactoryGirl.build(:human_cost, month: "January", year: 2013, branch: @branch)
        expect(failedItem).not_to be_valid
        expect(failedItem.errors['month']).to eq(["A cost for this period is already present"])
      end

      it "should be valid" do
        passItem = FactoryGirl.build(:human_cost, month: "February", year: 2013, branch: @branch)
        expect(passItem).to be_valid
      end
    end
  end

end
