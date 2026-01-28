class CreateProjects < ActiveRecord::Migration[7.2]
  def change
    create_table :projects do |t|
      t.references :organization, null: false, foreign_key: { on_delete: :cascade }
      t.references :creator, foreign_key: { to_table: :users, on_delete: :nullify }

      t.string :name, null: false
      t.timestamps
    end

    # ensure the project name is unique inside an organization
    add_index :projects, [ :organization_id, :name ], unique: true
  end
end
