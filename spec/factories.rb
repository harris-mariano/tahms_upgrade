require 'factory_girl'

FactoryGirl.define do
  factory :system_notification do
    type 1
    target nil
    details "MyText"
    message_key "MyString"
    user nil
  end
  factory :permission do
    key "Company"
    permit 1
    association :user_group, factory: :user_group, name: 'User Group 1', strategy: :build
    category 0
    access_all_branch false
  end

  factory :user_group do
    name "MyString"
  end

  factory :human_cost do
    month "January"
    year 2013
    association :branch, strategy: :build
    cost "9.99"
  end

  factory :branch do
    name
  end

  sequence :name do |n|
    "Name #{n}@ Name"
  end

  sequence :user_id do |n|
    "#{n}_#{Time.current.to_i}"
  end

  factory :user_team do
    name
  end

  factory :user do
    name
    password 'password'
    password_confirmation 'password'
    user_id
    association :user_team, factory: :user_team, name: 'team a', strategy: :build
    association :branch, factory: :branch, strategy: :build
    association :user_group, factory: :user_group, name: "User Group 1", strategy: :build
    timezone Timezone::DEFAULT_KEY
    locale Locale::ENGLISH
    is_permanent false
    sequence(:employee_number) { |n| (1000000 + n) }

    factory :operator do
      name "operator"
      password 'password'
      user_id 'valid_opt'
      association :user_team, factory: :user_team, name: 'team a'
    end

    factory :operator_with_user_work_log do
      name "operator"
      password 'password'
      user_id 'valid_opt'
      association :user_team, factory: :user_team, name: 'team a'
      after(:create) do |user|
        create(:user_work_log, user: user)
      end
    end

    factory :administrator do
      name "admin"
      password 'password'
      user_id 'valid_admin'
      association :user_team, factory: :user_team, name: 'team admin'
      is_permanent true
    end
  end

  factory :company do
    name
  end

  factory :game do
    name
    association :company, factory: :company
  end

  factory :main_category do
    en_name "WORK"
    ja_name "WORK"
  end

  factory :sub_category do
    en_name "test"
    ja_name "test"
    association :main_category
  end

  factory :user_work_log do
    work_start (40.minutes.ago)
    work_end Time.zone.now
    association :user, factory: :user, strategy: :build
    deleted_at nil
  end

  factory :user_task_log do
    task_start 29.minutes.ago
    task_end 2.minutes.ago
    comment 'valid comment'
    count '1'
    association :user_work_log, factory: :user_work_log
    association :category, factory: :main_category, en_name: 'WORK', ja_name: 'WORK', strategy: :build
    association :action, factory: :sub_category, en_name: 'Check E-Mail', ja_name: 'Check E-Mail', strategy: :build
    association :user, factory: :user, strategy: :build
  end

  factory :manual do
    version 'version 1'
    en_filename ''
    en_content_type 'application/pdf'
    en_file_size ''
    en_file_updated_at ''
    ja_filename ''
    ja_content_type 'application/pdf'
    ja_file_size ''
    ja_file_updated_at ''
    active_flag 0
    en_file_data ''
    ja_file_data ''
  end

  factory :setting do
    key "auto_end_time"
    value "10800"
  end

  factory :branch_game do
    association :branch
    association :game
    user_team_id ''
    position ''
  end

  factory :branch_sub_category do
    association :branch
    association :sub_category
    position ''
  end
end
