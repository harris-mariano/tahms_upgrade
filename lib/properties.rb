module Version
  CURRENT_VERSION = "4.5.0"
end

module Admin
  CRON_USER_NAME  = 'CRON SYSTEM'
  DEFAULT_USER_ID = 'administrator'
  EXCLUDED_ACTION_KEYS = [:permission_settings, :site_manual, :admin_settings]

  module SiteManual
    DOWNLOAD_PURPOSE = "download"
  end

  module DefaultRoot
    DEFAULT   = :index
    # HumanCost = :human_cost_matrix
  end

  module Attributes
    SEARCHABLE_ATTRIBUTES = {
      sub_category: [:id, :name],
      branch: [:id, :name],
      main_category: [:id, :name],
      company: [:id, :name],
      game: [:id, :name],
      user_team: [:id, :name],
      user: [:name, :login_id],
      user_task_log: [:name],
      user_work_log: [:name],
      system_notification: [],
      human_cost: [:id, :month, :year, :cost]
    }
  end

  module Fields
    DEFAULT_STATISTICS_FIELDS = ["name", "summary_time", "average_time", "count"]
    SUB_CATEGORY_STATISTICS   = ["action_name", "summary_time", "average_time", "count"]
    ACCOMPLISHMENT_STATISTICS = ["name", "summary_time", "average_time", "count"]

    TOTAL = "total"

    module Accomplishments
      MAIN_CATEGORIES = ["name", "summary_time", "average_time", "count"]

      ZERO_SUMMARY_TYPE = 0
      WORK_SUMMARY_TYPE = 1
      ETC_SUMMARY_TYPE  = 3
      REST_SUMMARY_TYPE = 4
      GAME_SUMMARY_TYPE = 5

      TYPES = [
        ZERO_SUMMARY_TYPE,
        WORK_SUMMARY_TYPE,
        ETC_SUMMARY_TYPE,
        REST_SUMMARY_TYPE,
        GAME_SUMMARY_TYPE
      ]
    end

    module GameStatistics
      COMPLETE_GAME_STATISTICS  = ["company", "company_total_count", "company_total_average_time", "name", "count", "summary_time", "average_time"]
      GAME_STATISTICS           = ["game_name", "count", "summary_time", "average_time"]
    end

    module TodayStatus
      BAR_GRAPH = "bar"
      PIE_GRAPH = "pie"

      TEAM_SCOPE = "0"
      USER_SCOPE = "1"
    end
  end

  module CommonColumns
    TIME_COLUMNS = ["average_time", "summary_time", "company_total_average_time"]
  end

  module HumanCostChart
    DEFAULT_FIELDS  = {"item_name" => "Game", "total_duration" => "Assign Time", "total_cost" => "Cash out"}
  end

  module FormInput
    ALL = 0
  end

  module Sort
    module UserRank
      TOTAL_WORK_TIME   = "total_work_time"
      AVERAGE_WORK_TIME = "average_work_time"
      TOTAL_COUNT       = "total_count"

      ALL_SORTS         = [TOTAL_WORK_TIME, AVERAGE_WORK_TIME, TOTAL_COUNT]
    end
  end

  module FormPurpose
    LIST_ITEMS     = "list_items"
    TASK_END_CHECK = "task_end_check"
    TASK_END_EXEC  = "task_end_exec"
    WORK_END_CHECK = "work_end_check"
    WORK_END_EXEC  = "work_end_exec"
  end

  module RequiredFields
    SCOPE   = "scope"
    ACTION  = "action_id"
    GAME    = "game_id"
  end
end

module API
  module ResponseCodes
    BAD_REQUEST   = 400
    UNAUTHORIZED  = 403 # FIXME: 403 is Forbidden and 401 is unauthorized
    SUCCESS       = 200

    # CUSTOM
    VALIDATION_FAILED   = 440
    WORKLOG_NONEXISTENT = 441
    WORKLOG_ALREADY_END = 442
    TASKLOG_ALREADY_END = 443
    ASSOCIATION_UNENDED = 450
    ACTIVERECORD_MYSQL  = 460
  end
end

module DefaultProperties
  module MainCategories
    ETC  = "ETC"
    WORK = "WORK"
    REST = "REST"
  end
end

module Hotkeys
  module TaskForm
    module Category
      ID    = 1
      MAIN  = 'ctrl'
      SUB   = nil
    end

    module Action
      ID    = 2
      MAIN  = 'ctrl'
      SUB   = nil
    end

    module Game
      ID    = 3
      MAIN  = 'ctrl'
      SUB   = nil
    end

    module GameBoost
      ID    = 3
      MAIN  = 'ctrl'
      SUB   = 'shift'
    end

    module Comment
      ID    = 4
      MAIN  = 'ctrl'
      SUB   = nil
    end

    module Count
      ID    = 5
      MAIN  = 'ctrl'
      SUB   = nil
    end

    module StartEndButton
      ID    = 'enter'
      MAIN  = nil
      SUB   = 'shift'
    end

    module CloseErrors
      ID    = 'esc'
      MAIN  = nil
      SUB   = nil
    end

    module Refresh
      ID    = 'r'
      MAIN  = 'ctrl'
      SUB   = 'shift'
    end
  end

  module TaskLogs
    module Toggle
      ID    = 't'
      MAIN  = 'ctrl'
      SUB   = 'shift'
    end
  end
end

module Locale
  ENGLISH = :en
  JAPANESE = :ja

  ALLOWABLE_LOCALES = [ENGLISH, JAPANESE]
  DEFAULT = ENGLISH

  ICONS = {ENGLISH => 'star-o',  JAPANESE => 'circle'}
  COLOR = {ENGLISH => 'black', JAPANESE => 'red'}
end

module Pagination
  DEFAULT   = 20
  TASK_LOGS = 15

  module TaskHistory
    DEFAULT = 5
    ALL = [DEFAULT, 10, 20]
  end
end

module RadioScope
  MONTHLY = 'monthly'
  DAILY   = 'daily'

  YES = 1
  NO  = 0
end

module Sort
  ASCENDING   = "asc"
  DESCENDING  = "desc"
end

module TimeLimits
  YEAR = 1.year
end

module Timezone
  SELECTED_TIMEZONE = {"philippines" => ActiveSupport::TimeZone["Asia/Manila"], "japan" => ActiveSupport::TimeZone["Japan"]}
  ICONS = {"philippines" => 'sun-o', "japan" => 'circle'}
  COLOR = {"philippines" => 'yellow', "japan" => 'red'}
  DEFAULT = ActiveSupport::TimeZone["Japan"]
  DEFAULT_KEY = "japan"
end

module Conversions
  SECONDS_IN_HOURS = 3600
end

module FileTypes
  XLS = "application/xls"
end

class NotFoundException < StandardError
  def initialize(data = nil)
    @data = data
  end
end

module Exceptions
  class UserPermanentException < StandardError
  end

  class LockedResourceException < StandardError
  end
end

module ANSI
  INITIALIZE = 0
  TERMINAROR = [0, 21, 22, 23, 24, 25, 27, 28, 29, 39]

  FONT_STYLE = {
    1 => :bold,
    2 => :normal,
    3 => :italic
  }

  DECORATION = {
    4 => :underline,
    5 => :blink,
    9 => :"line-through"
  }

  FORE_COLOR = {
    30 => :black,
    31 => :red,
    32 => :green,
    33 => :yellow,
    34 => :blue,
    35 => :magenta,
    36 => :cyan,
    37 => :lightgray,
    39 => :white,
    90 => :darkgrey,
    91 => :lightred,
    92 => :lightgreen,
    93 => :lightyellow,
    94 => :lightblue,
    95 => :lightmagenta,
    96 => :lightcyan,
    97 => :white
  }

  BACK_COLOR = {
    40 => :black,
    41 => :red,
    42 => :green,
    43 => :yellow,
    44 => :blue,
    45 => :magenta,
    46 => :cyan,
    47 => :lightgray,
    49 => :none,
    100 => :darkgray,
    101 => :lightred,
    102 => :lightgreen,
    103 => :lightyellow,
    104 => :lightblue,
    105 => :lightmagenta,
    106 => :lightcyan,
    107 => :white
  }

  SUPPORTED = ([INITIALIZE] + TERMINAROR + FONT_STYLE.keys + DECORATION.keys + FORE_COLOR.keys + BACK_COLOR.keys).uniq
end

module SQLStates
  END_TIME_BEHIND     = 50000
  LOG_ALREADY_STARTED = 50001
  OVERLAPPING_RECORDS = 50002
  TASK_STILL_PROGRESS = 50003
  TASK_START_OUT      = 50004
  TASK_END_OUT        = 50005
end

module Triggers
  WORK_LOG = %Q(
  IF NEW.work_start IS NOT NULL AND NEW.work_end IS NOT NULL AND NEW.work_end < NEW.work_start
  THEN
    SIGNAL SQLSTATE '#{SQLStates::END_TIME_BEHIND}' SET MESSAGE_TEXT = 'VALIDATION FAILED: END TIME is behind START TIME';
  END IF;

  IF (NEW.work_start IS NOT NULL) AND (NEW.work_end IS NULL) AND (SELECT COUNT(id) FROM user_work_logs
    WHERE id != NEW.id AND work_start IS NOT NULL AND work_end IS NULL AND user_id = NEW.user_id) > 0
  THEN
    SIGNAL SQLSTATE '#{SQLStates::LOG_ALREADY_STARTED}' SET MESSAGE_TEXT = 'VALIDATION FAILED: A Log has already been started';
  END IF;

  IF NEW.work_start IS NOT NULL AND (SELECT COUNT(id) FROM user_work_logs
    WHERE id != NEW.id AND NEW.work_start <= work_end AND IFNULL(NEW.work_end, NOW()) >= work_start AND user_id = NEW.user_id) > 0
  THEN
    SIGNAL SQLSTATE '#{SQLStates::OVERLAPPING_RECORDS}' SET MESSAGE_TEXT = 'VALIDATION FAILED: Overalpping Record';
  END IF;

  IF NEW.work_end IS NOT NULL AND (SELECT COUNT(id) FROM user_task_logs
    WHERE user_work_log_id = NEW.id AND task_end IS NULL AND user_id = NEW.user_id) > 0
  THEN
    SIGNAL SQLSTATE '#{SQLStates::TASK_STILL_PROGRESS}' SET MESSAGE_TEXT = 'VALIDATION FAILED: A Task Log is still in progress';
  END IF;
  )

  TASK_LOG = %Q(
  IF NEW.task_start IS NOT NULL AND NEW.task_end IS NOT NULL AND NEW.task_end < NEW.task_start
  THEN
    SIGNAL SQLSTATE '#{SQLStates::END_TIME_BEHIND}' SET MESSAGE_TEXT = 'VALIDATION FAILED: END TIME is behind START TIME';
  END IF;

  IF (NEW.task_start IS NOT NULL) AND (NEW.task_end IS NULL) AND (SELECT COUNT(id) FROM user_task_logs
    WHERE id != NEW.id AND task_start IS NOT NULL AND task_end IS NULL AND user_id = NEW.user_id) > 0
  THEN
    SIGNAL SQLSTATE '#{SQLStates::LOG_ALREADY_STARTED}' SET MESSAGE_TEXT = 'VALIDATION FAILED: A Log has already been started';
  END IF;

  IF NEW.task_start IS NOT NULL AND (SELECT COUNT(id) FROM user_task_logs
    WHERE id != NEW.id AND NEW.task_start <= task_end AND IFNULL(NEW.task_end, NOW()) >= task_start AND user_id = NEW.user_id) > 0
  THEN
    SIGNAL SQLSTATE '#{SQLStates::OVERLAPPING_RECORDS}' SET MESSAGE_TEXT = 'VALIDATION FAILED: Overalpping Record';
  END IF;

  IF NEW.task_start IS NOT NULL AND IFNULL((SELECT work_start FROM user_work_logs WHERE id = NEW.user_work_log_id), NOW()) > NEW.task_start
  THEN
    SIGNAL SQLSTATE '#{SQLStates::TASK_START_OUT}' SET MESSAGE_TEXT = 'VALIDATION FAILED: Task Start is out of bounds of Work Start';
  END IF;

  IF NEW.task_end IS NOT NULL AND IFNULL((SELECT work_end FROM user_work_logs WHERE id = NEW.user_work_log_id), NOW()) < NEW.task_end
  THEN
    SIGNAL SQLSTATE '#{SQLStates::TASK_END_OUT}' SET MESSAGE_TEXT = 'VALIDATION FAILED: Task End is out of bounds of Work End';
  END IF;
  )
end
