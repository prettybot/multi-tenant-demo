class CreateOrganizations < ActiveRecord::Migration[7.2]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.timestamps
    end

    add_index :organizations, :email, unique: true
  end
end
