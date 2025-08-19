# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rake db:seed (or created alongside the db with db:setup).
#
# Examples:
#
#   cities = City.create([{ name: 'Chicago' }, { name: 'Copenhagen' }])
#   Mayor.create(name: 'Emanuel', city: cities.first)
puts "\e[32m #{'-' * 20} STARTING TO ADD DEFAULT DATA #{'-' * 20} \e[0m"

# DEFAULT USERTEAM
puts " -- Adding Default Team"
print "    ->Before: (#{UserTeam.count}), After: "
UserTeam.find_or_create_by({name: "Default"})
puts "(#{UserTeam.count})"

# DEFAULT BRANCH
puts " -- Adding Default Branch"
print "    ->Before: (#{Branch.count}), After: "
Branch.find_or_create_by({name: "Japan"})
puts "(#{Branch.count})"

# DEFAULT USER
puts " -- Adding Default Users"
print "    ->Before: (#{User.count}), After: "
[{name: Admin::DEFAULT_USER_ID.capitalize, password: 'password', user_id: Admin::DEFAULT_USER_ID}, {name: 'Test', password: 'password', user_id: 'test_user'}].each do |user_detail|
  if(User.where(user_id: user_detail[:user_id]).blank?)
    User.create(user_id: user_detail[:user_id]) do |user|
      user.password = user_detail[:password]
      user.password_confirmation = user_detail[:password]
      user.name = user_detail[:name]
      user.branch_id = Branch.find_or_create_by({name: "Japan"}).id
      user.user_team = (UserTeam.first || UserTeam.find_or_create_by({name: "Default"}))
      user.timezone = Timezone::DEFAULT_KEY
      user.locale = Locale::DEFAULT
      user.is_permanent = user_detail[:user_id] == Admin::DEFAULT_USER_ID
    end
  end
end
puts "(#{User.count})"

# DEFAULT MAINCATEGORIES
puts " -- Adding default Main Categories"
print "    ->Before: (#{MainCategory.count}), After: "
MainCategory::DEFUALT_CATEGORIES.each do |x|
  MainCategory.find_or_create_by({en_name: x, ja_name: x})
end
raise "Failed to create MainCategories" if MainCategory.count.zero?
puts "(#{MainCategory.count})"

puts "\e[32m #{'-' * 20} DONE ADDING DEFAULT DATA #{'-' * 20} \e[0m"

# ======== EXTRA DATA ========

if ENV["EXTRA_DATA"] == "YES"
  puts "\e[32m #{'-' * 20} STARTING TO ADD EXTRA DATA #{'-' * 20} \e[0m"

  puts " -- Adding Sub Categories"
  print "    ->Before: (#{SubCategory.count}), After: "
  main_and_sub_categories = {}
  [
    ['Processing Mail', 'Compose Mail', 'Escalation Creation', 'Reply Check', 'Merge', 'Game Session', 'Info Gathering', 'Mass Reply', 'NNTR'],
    ['Meeting', 'Report Creation', 'Investigation/Coaching', 'QA', 'Forecast & Allocation', 'File Creation', 'Template Revise', 'Account/Project Preparation', 'Training'],
    ['Break', 'Lunch', 'System Down']
  ].each_with_index do |action_group, index|
    if main_category = MainCategory.find_by_en_name(MainCategory::DEFUALT_CATEGORIES[index])
      created_subs = (action_group - SubCategory.where(en_name: action_group, main_category_id: main_category.id)).map do |action_name|
        SubCategory.create({en_name: action_name, ja_name: action_name}) {|sub_category| sub_category.main_category = main_category}
      end

      main_and_sub_categories[main_category.id] = main_category.sub_category_ids
    end
  end
  puts "(#{SubCategory.count})"

  #Companies
  puts " -- Adding Companies and Games"
  print "    ->Before: (#{Company.count}) Companies : (#{Game.count}) Games, After: "
  company_and_games = {}
  {
    "GOEA"            => ["[EU] Puzzle & Dragons"],
    "GOE"             => ["Dokuro"],
    "Mistwalker"      => ["Terra Battle"],
    "Acquire"         => ["Fort Raiders SMAAASH!", "Road To Dragons"],
    "Glamo Inc."      => ["iRemocon"],
    "Ateam"           => ["Dark Summoners iOS", "Dark Summoners Android", "War Of Legions iOS", "War Of Legions Android", "Other", "[+]HOME"],
    "Mixi"            => ["Monster Strike"],
    "Klab"            => ["Lord Of The Dragons", "School Idol Festival", "Glee Forever!"],
    "Squeeze"         => ["Airbnb"],
    "Konami"          => ["Pes Manager", "Star Wars Force Collection"],
    "BandaiNamco"     => ["One Piece Treasure Cruise"],
    "Silicon Studio"  => ["Fantasica", "Angel Of Ishtaria"],
    "Nifty"           => ["Hello Kitty World"],
    "Ngames"          => ["Dynasty War"]
  }.each do |company_name, game_names|
    company         = Company.find_or_create_by({name: company_name})
    existing_games  = Game.where(name: game_names, company_id: company.id)
    created_games   = (game_names - existing_games.pluck(:name)).map {|game_name| Game.find_or_create_by({name: game_name}) {|game| game.company = company } }

    company_and_games[company.id] = (existing_games.pluck(:id) + created_games.map(&:id)).uniq
  end
  puts "(#{Company.count}) Companies : (#{Game.count}) Games"

  # BRANCHES
  puts " -- Adding Branch"
  print "    ->Before: (#{Branch.count}) Branches, After: "
  [ "Central City", "East City", "South City", "West City", "North City", "Briggs", "Reole", "Resembool", "Youswell" ].each do |branch_name|
    Branch.find_or_create_by({name: branch_name})
  end
  puts "(#{Branch.count}) Branches"

  # Users and UserTeams
  puts " -- Adding UserTeams and Users"
  print "    ->Before: (#{UserTeam.count}) UserTeams : (#{User.count}) Users, After: "
  team_and_users = {}
  [
    {
      name:    "エルリック兄弟 Erurikku-kyōdai",
      members: [
        {en: "Edward Elric",    ja: "エドワード・エルリック"},
        {en: "Alphonse Elric",  ja: "アルフォンス・エルリック"},
        {en: "Winry Rockbell",  ja: "ウィンリィ・ロックベル"},
        {en: "Izumi Curtis",    ja: "イズミ・カーティス"},
        {en: "Van Hohenheim",   ja: "ヴァン・ホーエンハイム"}
      ]
    },
    {
      name:    "Roy Mustang's squadron",
      members: [
        {en: "Roy Mustang",   ja: "ロイ・マスタング"},
        {en: "Riza Hawkeye",  ja: "リザ・ホークアイ"},
        {en: "Jean Havoc",    ja: "ジャン・ハボック"},
        {en: "Heymans Breda", ja: "ハイマンス・ブレダ"},
        {en: "Vato Falman",   ja: "ヴァトー・ファルマン"},
        {en: "Kain Fuery",    ja: "ケイン・フュリー"}
      ]
    },
    {
      name:    "アメストリス軍部 Amesutorisu Gunbu",
      members: [
        {en: "Maes Hughes",                 ja: "マース・ヒューズ"},
        {en: "Alex Louis Armstrong",        ja: "アレックス・ルイ・アームストロング"},
        {en: "Olivier Mira Armstrong",      ja: "オリヴィエ・ミラ・アームストロング"},
        {en: "Denny Brosh and Maria Ross",  ja: "デニー・ブロッシュ"},
        {en: "Sheska",                      ja: "シェスカ"},
        {en: "Solf J. Kimblee",             ja: "ゾルフ・J・キンブリー"},
        {en: "Shou Tucker",                 ja: "ショウ・タッカー"}
      ]
    },
    {
      name:    "ホムンクルス Homunkurusu",
      members: [
        {en: "Father",        ja: "お父様"},
        {en: "Lust",          ja: "ラスト"},
        {en: "Gluttony",      ja: "グラト二ー"},
        {en: "Envy",          ja: "エンヴィー"},
        {en: "Greed",         ja: "グリード"},
        {en: "Sloth",         ja: "スロウス"},
        {en: "Wrath",         ja: "ラース"},
        {en: "Pride",         ja: "プライド"},
        {en: "King Bradley",  ja: "キング・ブラッドレイ"}
      ]
    }
  ].each do |group_users_detail|
    team = UserTeam.find_or_create_by({name: group_users_detail[:name]})
    existing_users = User.where( user_id: group_users_detail[:members].map{|mems| mems[:en].tr(" ", "").underscore })
    acquired_users = []

    group_users_detail[:members].inject([]) do |result, user_detail|
      existing_record = existing_users.find{|user| user_detail[:en].tr(" ", "").underscore == user.user_id }

      if existing_record && existing_record.user_team_id == team.id
        acquired_users << existing_record.id
        next
      else
        user_detail[:en] = "#{user_detail[:en]}_#{Time.current.to_i}" unless existing_record.blank?
      end

      user = User.find_or_create_by(user_id: user_detail[:en].tr(" ", "").underscore) do |user|
        user.password               = "password"
        user.password_confirmation  = "password"
        user.name                   = "#{user_detail[:ja]} #{user_detail[:en]}"
        user.user_team_id           = team.id unless team.nil?
        user.branch_id              = Branch.where.not(name: "Default").pluck(:id).sample
        user.timezone               = Timezone::DEFAULT_KEY
        user.locale                 = Locale::DEFAULT
      end

      acquired_users << user.id
    end

    team_and_users[team.id] = acquired_users
  end
  puts "(#{UserTeam.count}) UserTeams : (#{User.count}) Users"

  # Create Task Logs
  puts " -- Adding UserWorkLogs and UserTaskLogs"
  puts "    ->Before: (#{UserWorkLog.count}) UserWorkLogs : (#{UserTaskLog.count}) UserTaskLogs"

  day_name_syms = Date::DAYNAMES.map{|d| d.downcase.to_sym}

  user_schedules = team_and_users.keys.inject(Date::DAYNAMES.map{|d| {d.downcase.to_sym => []}}.reduce({}, :merge)) do |schedules, team|
    user_ids = team_and_users[team]

    user_ids.each_with_index do |id, index|
      shift_number = (index % 3)
      start_day    = user_ids.length >= 6 ? (index.even? ? 0 : 2) : shift_number

      day_name_syms[start_day, 5].each do |day|
        (schedules[day][shift_number] ||= []) << id
      end
    end

    schedules
  end

  sub_catgory_time_alloc = {
    MainCategory.select("id").find_by_en_name(MainCategory::DEFUALT_CATEGORIES[0]).id => 15.minutes,
    MainCategory.select("id").find_by_en_name(MainCategory::DEFUALT_CATEGORIES[1]).id => 15.minutes,
    MainCategory.select("id").find_by_en_name(MainCategory::DEFUALT_CATEGORIES[2]).id => 30.minutes,
    "BLANK_TIME" => 10.minutes
  }

  category_keys           = main_and_sub_categories.keys + main_and_sub_categories.keys[0, 1] + main_and_sub_categories.keys[0, 1] + ["BLANK_TIME"]
  lunch_rest              = SubCategory.select("main_category_id, id").find_by_en_name "Lunch"
  break_rest              = SubCategory.select("main_category_id, id").find_by_en_name "Break"
  top_category_id         = MainCategory.select("id").find_by_en_name(MainCategory::DEFUALT_CATEGORIES[0]).id
  games                   = company_and_games.values.flatten
  divided_games           = Hash[team_and_users.keys.zip(games.each_slice(games.length / team_and_users.keys.length).to_a)]



  ((Date.yesterday - 3.months)..Date.yesterday).each do |date|
    complete_time = date.to_datetime
    inserts       = []

    [0, 1, 2].each do |shift|
      user_schedules[complete_time.strftime("%A").downcase.to_sym][shift].select{|n| n}.each do |user_id|
        user_shift_time = complete_time.change(hour: (shift * 8))
        end_time        = user_shift_time + 8.hour - 1.minute

        next unless UserWorkLog.where(work_start: user_shift_time..end_time, user_id: user_id).blank?

        worklog = UserWorkLog.create({user_id: user_id, work_start: user_shift_time})

        while (user_shift_time < end_time) do

          category, sub_category, time_duration = if (user_shift_time.hour >= 6 && user_shift_time.hour < 7) || (user_shift_time.hour >= 18 && user_shift_time.hour < 19)
            [break_rest.main_category_id, break_rest.id, 1.hour]
          elsif user_shift_time.hour >= 12 && user_shift_time.hour <= 13
            [lunch_rest.main_category_id, break_rest.id, 1.hour]
          else
            category      = category_keys.shuffle.sample
            sub_category  = (main_and_sub_categories[category] - [lunch_rest.id]).shuffle.sample rescue nil

            [category, sub_category, rand(1.minutes..sub_catgory_time_alloc[category])]
          end

          team = team_and_users.select{|key, array| array.include?(user_id) }.keys.first
          game = top_category_id == category ? "'#{divided_games[team].shuffle.sample}'" : "NULL"

          unless sub_category.nil?
            comment = "Shift: #{shift}, Date: #{date.in_time_zone.to_s}"

            inserts << "('#{worklog.id}', '#{user_id}', '#{category}', '#{sub_category}', #{game}, '#{comment}', '1', '#{user_shift_time.utc.to_s(:db)}', '#{(user_shift_time + time_duration).utc.to_s(:db)}')"
          end

          user_shift_time = user_shift_time + time_duration + 1.minute
        end

        worklog.work_end = user_shift_time
        puts "*** #{worklog.work_start} - #{worklog.work_end}"
        puts "#{worklog.to_json}"
        worklog.save!
      end
    end

    unless inserts.blank?
      sql = "INSERT INTO user_task_logs (`user_work_log_id`, `user_id`, `category_id`, `action_id`, `game_id`, `comment`, `count`, `task_start`, `task_end`) VALUES #{inserts.join(", ")}"

      connection = ActiveRecord::Base.connection
      connection.execute sql
      connection.close
    end

    puts "    ->#{date.to_s} : #{inserts.length} records (UserTaskLog)"
  end

  puts "    ->After: (#{UserWorkLog.count}) UserWorkLogs : (#{UserTaskLog.count}) UserTaskLogs"

  puts " -- Adding Human Costs"
  print "    ->Before: (#{HumanCost.count}), After: "
  starting  = UserTaskLog.order("task_start ASC").first.task_start
  ending    = UserTaskLog.order("task_start DESC").first.task_start
  current   = starting

  while current < ending do
    Branch.pluck(:id).each do |branch_id|
      hc = HumanCost.new month: Date::MONTHNAMES[current.month], year: current.year, branch_id: branch_id, cost: rand(100..500)
      hc.save
    end
    current = current.next_month
  end
  puts "(#{HumanCost.count})"

  puts "\e[32m #{'-' * 20} DONE ADDING EXTRA DATA #{'-' * 20} \e[0m"
end

puts "\e[32m #{'-' * 20} DATABASE IS SEEDED #{'-' * 20} \e[0m"
