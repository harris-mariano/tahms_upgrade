module ControllerHelpers
  def sign_in(user = double('user'))
    if user.nil?
      allow(request.env['warden']).to receive(:authenticate!).and_throw(:warden, {:scope => :user})
      allow(controller).to receive(:current_user).and_return(nil)
    else
      allow(request.env['warden']).to receive(:authenticate!).and_return(user)
      allow(controller).to receive(:current_user).and_return(user)
    end
  end

  def initialize_categories
    @work = find_or_create(:main_category, false, en_name: DefaultProperties::MainCategories::WORK, ja_name: DefaultProperties::MainCategories::WORK)
    @etc  = find_or_create(:main_category, false, en_name: DefaultProperties::MainCategories::ETC, ja_name: DefaultProperties::MainCategories::ETC)
    @rest = find_or_create(:main_category, false, en_name: DefaultProperties::MainCategories::REST, ja_name: DefaultProperties::MainCategories::REST)

    @action1 = FactoryGirl.create(:sub_category, en_name: "Processing E-Mail", ja_name: "Processing E-Mail", main_category_id: @work.id)
    @action2 = FactoryGirl.create(:sub_category, en_name: "Meeting", ja_name: "Meeting", main_category_id: @etc.id)
    @action3 = FactoryGirl.create(:sub_category, en_name: "Lunch", ja_name: "Lunch", main_category_id: @rest.id)

    @game = FactoryGirl.create(:game)
  end

  def create_logs(user)
    initialize_categories
    work_start, work_end = 24.hours.ago, 16.hours.ago
    @work_log = FactoryGirl.create(:user_work_log, work_start: work_start, work_end: work_end, user_id: user.id)

    @work_one_task = UserTaskLog.create({
      task_start: work_start + 5.minutes,
      task_end: work_start + 65.minutes,
      category: @work,
      action: @action1,
      game_id: @game.id,
      user_id: user.id,
      user_work_log_id: @work_log.id
    })

    UserTaskLog.create(
      task_start: work_start + 70.minutes,
      task_end: work_start + 120.minutes,
      category_id: @etc.id,
      action_id: @action2.id,
      user_id: user.id,
      user_work_log_id: @work_log.id,
      game_id: nil)

    UserTaskLog.create(
      task_start: work_start + 130.minutes,
      task_end: work_start + 190.minutes,
      category_id: @rest.id,
      action_id: @action3.id,
      user_id: user.id,
      user_work_log_id: @work_log.id,
      game_id: nil)

  end
end
