class CreateProjectsSharers < ActiveRecord::Migration[7.2]
  def change
    create_table :projects_sharers do |t|
      t.references :organization, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :project_id, null: false  # 手动创建，不自动添加外键
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.references :invited_by_user, foreign_key: { to_table: :users, on_delete: :nullify }
      t.datetime :revoked_at

      t.timestamps
    end

    # 添加 project_id 的索引
    add_index :projects_sharers, :project_id
    add_index :projects_sharers, [ :project_id, :user_id ], unique: true
    
    # 只添加复合外键，确保 organization_id 匹配
    add_foreign_key :projects_sharers, :projects,
                column: [:organization_id, :project_id],
                primary_key: [:organization_id, :id],
                name: 'fk_sharers_org_matches_project',
                on_delete: :cascade
  end
end

