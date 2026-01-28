# Authorization service for use across controllers, services, and background jobs
class AuthorizationService
  class << self
    # Authorize an action on a record
    # @raise [Pundit::NotAuthorizedError] if not authorized
    def authorize!(user, organization, record, action)
      policy = build_policy(user, organization, record)
      
      unless policy.public_send("#{action}?")
        raise Pundit::NotAuthorizedError.new(
          query: "#{action}?",
          record: record,
          policy: policy
        )
      end
      
      true
    end
    
    # Check if an action is authorized (returns boolean)
    def authorized?(user, organization, record, action)
      authorize!(user, organization, record, action)
    rescue Pundit::NotAuthorizedError
      false
    end
    
    # Get authorized scope for a model class
    def scope_for(user, organization, scope_class)
      context = build_context(user, organization)
      policy_class = policy_class_for(scope_class)
      policy_class::Scope.new(context, scope_class).resolve
    end
    
    # Build a policy instance
    def build_policy(user, organization, record)
      context = build_context(user, organization)
      policy_class = policy_class_for(record)
      policy_class.new(context, record)
    end
    
    private
    
    def build_context(user, organization)
      PunditContext.new(user, organization)
    end
    
    def policy_class_for(record)
      klass = record.is_a?(Class) ? record : record.class
      "#{klass}Policy".constantize
    end
  end
end
