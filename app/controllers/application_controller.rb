class ApplicationController < ActionController::Base
  include Pundit::Authorization
  
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  rescue_from JWT::ExpiredSignature, with: :unauthorized
  rescue_from JWT::DecodeError, with: :unauthorized
  rescue_from Pundit::NotAuthorizedError, with: :forbidden
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  before_action :authenticate_request!
  before_action :set_current_organization!

  def authenticate_request!
    token = auth_token
    payload = JwtUtil.decode(token)

    @current_user = User.find(payload[:user_id])
  rescue ActiveRecord::RecordNotFound
    unauthorized
  end

  def set_current_organization!
    org_id = organization_id_from_request
    return render(json: { error: "Missing organization id" }, status: :bad_request) if org_id.blank?

    # check if the user belongs to the org
    @current_organization = Organization
                              .joins(:memberships)
                              .where(memberships: { user_id: @current_user.id })
                              .find_by!(id: org_id)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not Found" }, status: :not_found
  end

  def auth_token
    header = request.headers["Authorization"]
    return nil unless header.present?

    header.split(" ").last # Bearer xxx
  end

  def unauthorized
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def forbidden
    render_error(message: "Access Denied", status: :forbidden)
  end

  def not_found
    render_error(message: "Resource not found", status: :not_found)
  end

  def organization_id_from_request
    request.headers["X-Organization-Id"].presence ||
      params[:organization_id].presence ||
      params[:org_id].presence
  end

  # Pundit helper
  def pundit_user
    PunditContext.new(@current_user, @current_organization)
  end

  # Response helpers
  def render_success(data: nil, message: "", status: :ok)
    render json: {
      success: true,
      message: message,
      data: data
    }, status: status
  end

  def render_error(message: "Error", data: nil, status: :unprocessable_entity)
    render json: {
      success: false,
      message: message,
      data: data
    }, status: status
  end
end
