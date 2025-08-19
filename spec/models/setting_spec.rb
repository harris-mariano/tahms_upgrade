require 'rails_helper'

describe Setting, :type => :model do

  describe "Active Record Associations" do
    it { is_expected.to validate_uniqueness_of :key }
  end

  describe "Responsiveness" do
    it { should respond_to(:key) }
    it { should respond_to(:value) }
  end

  describe "class methods" do
    context "#self.get_auto_end_hours" do
      it "returns auto end hours" do
        expect(Setting.get_auto_end_hours).to eq(Setting.auto_end_time.to_i / 3600)
      end
    end

    context "#self.get_auto_end_minutes" do
      it "returns auto end minutes" do
        expect(Setting.get_auto_end_minutes).to eq((Setting.auto_end_time.to_i % 3600) / 60)
      end
    end

    context "#self.method_missing" do
      before { Setting.populate_settings }

      it "should return new setting record" do
        expect(Setting.auto_end_time).to eq("10800")
      end

      it "should catch error" do
        expect{Setting.one}.to raise_error(NoMethodError)
      end
    end

    context "#self.populate_settings" do
      it "should populate table settings" do
        Setting.populate_settings
        expect(Setting.find_by(key: "auto_end_time").value).to eq("10800")
        expect(Setting.find_by(key: "game_order").value).to eq(nil)
        expect(Setting.find_by(key: "sub_category_order").value).to eq(nil)
      end
    end
  end

  describe "destroy setting" do

    before(:each) do
      Setting.populate_settings
      @id = Setting.last.id
      expect(Setting.exists?(@id)).to be true
    end

    it "should destroy setting" do
      expect{Setting.destroy(@id)}.to change{Setting.count}.by(-1)
      expect(Setting.exists?(@id)).to be false
    end
  end

end