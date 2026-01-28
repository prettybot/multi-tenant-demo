# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_01_28_171108) do
  create_table "audit_logs", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "resource_type", null: false
    t.bigint "resource_id", null: false
    t.string "action", null: false, comment: "create/update/delete"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_audit_logs_on_organization_id"
    t.index ["resource_type", "resource_id"], name: "index_audit_logs_on_resource"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
    t.check_constraint "`action` in (_utf8mb4'create',_utf8mb4'update',_utf8mb4'delete')", name: "check_audit_log_action"
  end

  create_table "memberships", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "organization_id", null: false
    t.string "role", default: "guest", null: false, comment: "org_admin/manager/member/guest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
    t.index ["user_id", "organization_id"], name: "index_memberships_on_user_id_and_organization_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
    t.check_constraint "`role` in (_utf8mb4'org_admin',_utf8mb4'manager',_utf8mb4'member',_utf8mb4'guest')", name: "check_membership_role"
  end

  create_table "organizations", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_organizations_on_email", unique: true
  end

  create_table "projects", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "creator_id"
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_projects_on_creator_id"
    t.index ["organization_id", "name"], name: "index_projects_on_organization_id_and_name", unique: true
    t.index ["organization_id"], name: "index_projects_on_organization_id"
  end

  create_table "projects_participants", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "project_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "project_id"], name: "fk_participants_org_matches_project"
    t.index ["organization_id"], name: "index_projects_participants_on_organization_id"
    t.index ["project_id", "user_id"], name: "index_projects_participants_on_project_id_and_user_id", unique: true
    t.index ["project_id"], name: "index_projects_participants_on_project_id"
    t.index ["user_id"], name: "index_projects_participants_on_user_id"
  end

  create_table "projects_sharers", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "project_id", null: false
    t.bigint "user_id", null: false
    t.bigint "invited_by_user_id"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invited_by_user_id"], name: "index_projects_sharers_on_invited_by_user_id"
    t.index ["organization_id", "project_id"], name: "fk_sharers_org_matches_project"
    t.index ["organization_id"], name: "index_projects_sharers_on_organization_id"
    t.index ["project_id", "user_id"], name: "index_projects_sharers_on_project_id_and_user_id", unique: true
    t.index ["project_id"], name: "index_projects_sharers_on_project_id"
    t.index ["user_id"], name: "index_projects_sharers_on_user_id"
  end

  create_table "tasks", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "creator_id"
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_tasks_on_creator_id"
    t.index ["organization_id", "project_id"], name: "fk_tasks_org_matches_project"
    t.index ["organization_id"], name: "index_tasks_on_organization_id"
    t.index ["project_id", "name"], name: "index_tasks_on_project_id_and_name", unique: true
    t.index ["project_id"], name: "index_tasks_on_project_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "nickname", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "platform_role", default: "user", null: false, comment: "super_admin/user"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "`platform_role` in (_utf8mb4'super_admin',_utf8mb4'user')", name: "check_user_platform_role"
  end

  add_foreign_key "memberships", "organizations", on_delete: :cascade
  add_foreign_key "memberships", "users", on_delete: :cascade
  add_foreign_key "projects", "organizations", on_delete: :cascade
  add_foreign_key "projects", "users", column: "creator_id", on_delete: :nullify
  add_foreign_key "projects_participants", "organizations", on_delete: :cascade
  add_foreign_key "projects_participants", "projects", column: ["organization_id", "project_id"], primary_key: ["organization_id", "id"], name: "fk_participants_org_matches_project"
  add_foreign_key "projects_participants", "users", on_delete: :cascade
  add_foreign_key "projects_sharers", "organizations", on_delete: :cascade
  add_foreign_key "projects_sharers", "projects", column: ["organization_id", "project_id"], primary_key: ["organization_id", "id"], name: "fk_sharers_org_matches_project"
  add_foreign_key "projects_sharers", "users", column: "invited_by_user_id", on_delete: :nullify
  add_foreign_key "projects_sharers", "users", on_delete: :cascade
  add_foreign_key "tasks", "organizations", on_delete: :cascade
  add_foreign_key "tasks", "projects", column: ["organization_id", "project_id"], primary_key: ["organization_id", "id"], name: "fk_tasks_org_matches_project"
  add_foreign_key "tasks", "users", column: "creator_id", on_delete: :nullify
end
