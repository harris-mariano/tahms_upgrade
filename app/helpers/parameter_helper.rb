module ParameterHelper
  private

  def branch_parameter_fix!
    params[:branch_id] = if can_access_all_branches?
      if params[:submitted].nil?
        if params[:branch_id] == ""
          Admin::FormInput::ALL
        else
          params[:branch_id].blank? ? current_user.branch_id : params[:branch_id]
        end
      else
        params[:branch_id]
      end
    else
      current_user.branch_id
    end
  end

  def permitted_params
    params.permit!

    params
  end

  def modify_from_to_params!
    params[:from] = if (Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')) rescue nil).nil?
      Date.current.at_beginning_of_month.strftime(t('admin.misc.filter_date_format_strftime'))
    else
      params[:from]
    end

    params[:to] = if (Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')) rescue nil).nil?
      Date.current.strftime(t('admin.misc.filter_date_format_strftime'))
    else
      params[:to]
    end
  end
end
