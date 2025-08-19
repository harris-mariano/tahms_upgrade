require 'rails_helper'

RSpec.describe Game, type: :model do
  let(:game_instance) { FactoryGirl.create(:game) }

  describe "Active Record Associations" do
    it { is_expected.to have_many :branch_games }
    it { is_expected.to have_many :user_task_logs }
    it { is_expected.to have_many(:branches).through(:branch_games)}
    it { is_expected.to belong_to :company }
    it { is_expected.to have_and_belong_to_many :user_teams }
  end

  describe "Validations" do
    it { is_expected.to validate_presence_of :name }
    it { is_expected.to validate_uniqueness_of :name }
  end

  describe "non-class methods" do
    let(:game){ FactoryGirl.create(:game, name: "GameName", company: FactoryGirl.create(:company, name: 'game_company')) }
    subject{game}

    describe "responsiveness" do
      it {should respond_to(:name)}
      it {should respond_to(:company)}
      it {should respond_to(:branches)}
      it {should respond_to(:branch_games)}
      it {should respond_to(:user_teams)}
      it {should respond_to(:user_task_logs)}
    end

    describe "#name_with_company" do
      it "should return game name with company name" do
        expect(game.name_with_company).to eq("GameName (game_company)")
      end
    end

    describe "delete game" do
      before(:each) do
        @id = game.id
        expect(Game.exists?(@id)).to be true
      end

      it "should delete game" do
         Game.destroy(@id)
         expect(Game.exists?(@id)).to be false
      end
    end
  end

  describe "class methods" do
    before :each do
      (1..10).each do |game|
        FactoryGirl.create(:game, name: "Game #{game}")
      end

      ["Japan","Manila","Zimbabwe"].each do |location|
        FactoryGirl.create(:branch, name: location)
      end
    end

    describe "#arranged" do
      it "returns games arranged in order" do
        expect(Game.arranged.as_json).to eq Game.all.as_json
      end

      context "after changing order" do
        it "returns games in specified order" do
          games = Game.all.map(&:id).shuffle
          Game.set_order nil, games

          expect(Game.arranged.as_json).to eq Game.order("field(id, #{games.join(',')})").as_json
        end
      end

      context "changing order per branch" do
        it "returns games in specified order based on branch" do
          hashes = []
          Branch.all.each do |branch|
            games = Game.all.map(&:id).shuffle
            Game.set_order branch.id, games
            hashes << {games: games, branch: branch.id}
          end

          hashes.each do |hash|
            expect(Game.arranged(hash[:branch]).as_json).to eq Game.order("field(id, #{hash[:games].join(',')})").as_json
          end

          expect(Game.arranged(nil).as_json).to eq Game.all.as_json
        end

        context "when a certain branch does not have a specified order" do
          context "there is a default order specified (branch=nil)" do
            it "uses default order" do
              games_default = Game.all.map(&:id).shuffle
              Game.set_order nil, games_default
              branch = Branch.first
              Game.clear_order branch.id

              expect(Game.arranged(branch.id).as_json).to eq(Game.arranged.as_json)
            end
          end
          context "there is no default order specified" do
            it "uses rails' default order (by id)" do
              branch = Branch.first
              Game.clear_order branch.id
              Game.clear_order nil

              expect(Game.arranged(branch.id).as_json).to eq(Game.all.as_json)
            end
          end
        end
      end

      context "adding a game" do
        it "adds the new game to the top of list" do
          games = Game.all.map(&:id).shuffle
          Game.set_order nil, games

          new_game = Game.create(name: "A New Game", company: Company.create(name: "New Company"))
          expect(Game.arranged.map(&:id)).to eq ([new_game.id] + games)
        end
      end

      context "deleting a game" do
        it "removes the game from the list" do
          games = Game.all.map(&:id).shuffle
          Game.set_order nil, games

          selected_game = Game.find games.sample
          selected_game.destroy

          expect(Game.arranged).to_not include selected_game
        end
      end
    end

    describe "#set_order" do
      it "sets the game order for a branch" do
        games = Game.all.map(&:id).shuffle
        Game.set_order nil, games
        expect(Game.get_order_string).to eq games.join(',')
      end

      context "when setting to a branch that already has an order" do
        it "changes to the new order" do
          branch = Branch.first
          games = Game.all.map(&:id).shuffle
          Game.set_order branch.id, games
          new_games = games.shuffle
          Game.set_order branch.id, new_games
          expect(Game.get_order_string(branch.id)).to eq new_games.join(',')
        end
      end
    end
  end
end
