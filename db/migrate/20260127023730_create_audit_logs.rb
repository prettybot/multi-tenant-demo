class CreateAuditLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :audit_logs do |t|
      # do not use foreign key constraints to preserve audit history
      t.references :organization, null: false
      t.references :user, null: false

      t.references :resource, polymorphic: true, null: false
      t.string :action, null: false, comment: "create/update/delete"
      t.timestamps
    end

    add_check_constraint :audit_logs,
                         "action IN ('create', 'update', 'delete')",
                         name: 'check_audit_log_action'
  end
end
