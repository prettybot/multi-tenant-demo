class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.string :nickname, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :platform_role, null: false, default: "user", comment: "super_admin/user"

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_check_constraint :users, 
                     "platform_role IN ('super_admin', 'user')",
                     name: 'check_user_platform_role'
  end
end
