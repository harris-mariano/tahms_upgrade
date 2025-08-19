class MakeAdministratorPermanent < ActiveRecord::Migration
  def change
    User.where(user_id: Admin::DEFAULT_USER_ID).update_all(is_permanent: true)
  end
end
