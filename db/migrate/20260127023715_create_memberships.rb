class CreateMemberships < ActiveRecord::Migration[7.2]
  def change
    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.references :organization, null: false, foreign_key: { on_delete: :cascade }

      t.string :role, null: false, comment: "org_admin/manager/member/guest", default: "guest"
      t.timestamps
    end

    add_index :memberships, [ :user_id, :organization_id ], unique: true
    add_check_constraint :memberships, 
                     "role IN ('org_admin', 'manager', 'member', 'guest')",
                     name: 'check_membership_role'
  end
end
