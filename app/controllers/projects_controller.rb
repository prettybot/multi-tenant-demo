class ProjectsController < ApplicationController
  def show
    # policy_scope ensures organization isolation
    # find raises ActiveRecord::RecordNotFound if not found (handled by rescue_from)
    project = policy_scope(Project).find(params[:id])

    # authorize checks permissions (raises Pundit::NotAuthorizedError if denied)
    authorize project

    render_success(data: project.as_json)
  end
end
