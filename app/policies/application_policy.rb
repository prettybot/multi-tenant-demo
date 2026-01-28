# Base policy class for all policies
class ApplicationPolicy
  attr_reader :context, :record

  def initialize(context, record)
    @context = context
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  # Scope for filtering records based on authorization
  class Scope
    attr_reader :context, :scope

    def initialize(context, scope)
      @context = context
      @scope = scope
    end

    def resolve
      raise NotImplementedError, "You must define #resolve in #{self.class}"
    end

    private

    def user
      context.user
    end

    def organization
      context.organization
    end

    def role
      context.role
    end

    def platform_role
      context.platform_role
    end

    def super_admin?
      context.super_admin?
    end
  end

  private

  def user
    context.user
  end

  def organization
    context.organization
  end

  def role
    context.role
  end

  def platform_role
    context.platform_role
  end

  def super_admin?
    context.super_admin?
  end
end
