class TasksController < ApplicationController
  def update
    # policy_scope ensures organization isolation
    task = policy_scope(Task).find(params[:id])
    
    # authorize checks if user can update this task
    authorize task
    
    task.update!(task_params)
    
    render_success(data: task.as_json)
  end

  private

  def task_params
    params.require(:task).permit(:name, :description, :project_id)
  end
end
