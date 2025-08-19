require 'rails_helper'

RSpec.describe SubCategory, type: :model do

  describe "Active Record Associations" do
    it { is_expected.to belong_to :main_category }
    it { is_expected.to have_many :branch_sub_categories }
    it { is_expected.to have_many(:branches).through(:branch_sub_categories) }
    it { is_expected.to have_many(:user_task_logs).with_foreign_key('action_id') }

    it { is_expected.to validate_uniqueness_of :en_name }
    it { is_expected.to validate_uniqueness_of :ja_name }
    it { is_expected.to validate_presence_of :en_name }
    it { is_expected.to validate_presence_of :ja_name }
    it { is_expected.to validate_presence_of :main_category }
  end

  describe "Responsiveness" do
     let(:sub_category){FactoryGirl.create(:sub_category, en_name: "Hello", ja_name: "Hello" )}
     subject{sub_category}

     it {should respond_to(:en_name)}
     it {should respond_to(:ja_name)}
     it {should respond_to(:main_category)}
     it {should respond_to(:user_task_logs)}
     it {should respond_to(:branches)}
     it {should respond_to(:branch_sub_categories)}
  end

  describe "class methods" do
    before :each do
      main_category = FactoryGirl.create(:main_category)
      (1..10).each do |sub_category|
        FactoryGirl.create(:sub_category, en_name: "SubCategory #{sub_category}", ja_name: "SubCategory #{sub_category}", main_category: main_category)
      end

      ["Japan","Manila","Zimbabwe"].each do |location|
        FactoryGirl.create(:branch, name: location)
      end
    end

    describe "#arranged" do
      it "returns subcategories arranged in order" do
        expect(SubCategory.arranged).to eq SubCategory.all
      end

      context "after changing order" do
        it "returns subcategories in specified order" do
          sub_categories = SubCategory.all.map(&:id).shuffle
          SubCategory.set_order nil, sub_categories

          expect(SubCategory.arranged.as_json).to eq SubCategory.order("field(id, #{sub_categories.join(',')})").as_json
        end
      end

      context "changing order per branch" do
        it "returns subcategories in specified order based on branch" do
          hashes = []
          Branch.all.each do |branch|
            sub_categories = SubCategory.all.map(&:id).shuffle
            SubCategory.set_order branch.id, sub_categories
            hashes << {sub_categories: sub_categories, branch: branch.id}
          end

          hashes.each do |hash|
            expect(SubCategory.arranged(hash[:branch]).as_json).to eq SubCategory.order("field(id, #{hash[:sub_categories].join(',')})").as_json
          end

          expect(SubCategory.arranged(nil).as_json).to eq SubCategory.all.as_json
        end

        context "when a certain branch does not have a specified order" do
          context "there is a default order specified (branch=nil)" do
            it "uses default order" do
              sub_categories_default = SubCategory.all.map(&:id).shuffle
              SubCategory.set_order nil, sub_categories_default
              branch = Branch.first
              SubCategory.clear_order branch.id

              expect(SubCategory.arranged(branch.id).as_json).to eq(SubCategory.arranged.as_json)
            end
          end
          context "there is no default order specified" do
            it "uses rails' default order (by id)" do
              branch = Branch.first
              SubCategory.clear_order branch.id
              SubCategory.clear_order nil

              expect(SubCategory.arranged(branch.id).as_json).to eq(SubCategory.all.as_json)
            end
          end
        end
      end

      context "adding a sub category" do
        it "adds the new sub category to the top of list" do
          sub_categories = SubCategory.all.map(&:id).shuffle
          SubCategory.set_order nil, sub_categories

          new_sub_category = SubCategory.create(en_name: "A New SubCategory")
          new_sub_category.save(validate: false)
          expect(SubCategory.arranged.map(&:id)).to eq ([new_sub_category.id] + sub_categories)
        end
      end

      context "deleting a sub category" do
        it "removes the sub category from the list" do
          sub_categories = SubCategory.all.map(&:id).shuffle
          SubCategory.set_order nil, sub_categories

          selected_sub_category = SubCategory.find sub_categories.sample
          selected_sub_category.destroy

          expect(SubCategory.arranged).to_not include selected_sub_category
        end
      end
    end

    describe "#set_order" do
      it "sets the game order for a branch" do
        sub_categories = SubCategory.all.map(&:id).shuffle
        SubCategory.set_order nil, sub_categories
        expect(SubCategory.get_order_string).to eq sub_categories.join(',')
      end

      context "when setting to a branch that already has an order" do
        it "changes to the new order" do
          branch = Branch.first
          sub_categories = SubCategory.all.map(&:id).shuffle
          SubCategory.set_order branch.id, sub_categories
          new_sub_categories = sub_categories.shuffle
          SubCategory.set_order branch.id, new_sub_categories
          expect(SubCategory.get_order_string(branch.id)).to eq new_sub_categories.join(',')
        end
      end
    end
  end
end
