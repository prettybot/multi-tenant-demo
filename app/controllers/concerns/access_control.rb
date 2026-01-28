module AccessControl
  extend ActiveSupport::Concern

  def can_read_project?(project)
    role = @current_user.role_in_org(@current_organization)
    return false unless role

    case role
    when "org_admin"
      true
    when "manager"
      project.participants.exists?(@current_user.id)
    when "guest"
      project.shared_users.exists?(@current_user.id)
    else
      false
    end
  end

  def can_update_project?(project)
    role = @current_user.role_in_org(@current_organization)
    return false unless role

    case role
    when "org_admin"
      true
    when "manager"
      project.participants.exists?(@current_user.id)
    else
      false
    end
  end

  def can_read_task?(task)
    role = @current_user.role_in_org(@current_organization)
    case role
    when "org_admin"
      true
    when "member"
      @current_user.tasks.exists?(task.id)
    else
      false
    end
  end

  def can_update_task?(task)
    can_read_task?(task)
  end
end
