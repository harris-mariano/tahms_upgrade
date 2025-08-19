class ProfilesPolicy < HeadlessPolicy
  # Providing this for read and update permit
  [:index, :show, :create, :new, :update, :edit, :destroy].each do |action_name|
    define_method "#{action_name}?" do
      true
    end
  end

  def wiki?
    true
  end

  def settings?
    true
  end
end
