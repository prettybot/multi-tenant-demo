class CreateTasks < ActiveRecord::Migration[7.2]
  def change
    create_table :tasks do |t|
      t.bigint :project_id, null: false  # 手动创建，不自动添加外键
      t.references :creator, foreign_key: { to_table: :users, on_delete: :nullify }
      # redundant field for query performance and tenant isolation
      t.references :organization, null: false, foreign_key: { on_delete: :cascade }
      t.string :name, null: false
      t.text :description
      t.timestamps
    end

    # 添加 project_id 的索引
    add_index :tasks, :project_id

    # add extra constraint to ensure task belongs to same organization as its project
    add_foreign_key :tasks, :projects,
                    column: [ :organization_id, :project_id ],
                    primary_key: [ :organization_id, :id ],
                    name: 'fk_tasks_org_matches_project',
                    on_delete: :cascade

    # prevent duplicate task names within same project
    add_index :tasks, [ :project_id, :name ], unique: true
  end
end
