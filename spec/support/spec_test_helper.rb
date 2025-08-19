module SpecTestHelper
  def login(user)
    request.session[:user] = user.id
  end

  def current_user
    User.find(request.session[:user])
  end

  def start_work(worklog)
    request.session[:worklog] = worklog.id
  end

  def current_work_log
    UserWorkLog.find(request.session[:worklog])
  end

  def find_or_create(class_sym, all = false, conditions = {})
    klass = class_sym.to_s.classify.constantize
    scope = klass.where(conditions)

    item = all ? scope : scope.first
    item || FactoryGirl.create(class_sym, conditions)
  end
end