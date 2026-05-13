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

ActiveRecord::Schema[8.0].define(version: 2025_07_03_102202) do
  create_table "a_post_images", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "a_post_id"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.datetime "attachment_updated_at", precision: nil
    t.string "context", limit: 50
    t.text "detail"
    t.integer "position"
  end

  create_table "a_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "title"
    t.text "product_type"
    t.string "name"
    t.text "leather_product_type"
    t.text "description"
    t.string "code", limit: 25
    t.string "color", limit: 50
    t.text "short_url"
    t.text "redirect_url"
    t.integer "a_product_property_id"
    t.integer "group_partern_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.text "common"
    t.text "sort_product_type"
    t.text "private"
  end

  create_table "accounts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name", limit: 100
    t.text "address"
    t.text "full_name", null: false
    t.text "address1", null: false
    t.text "address2", null: false
    t.text "city", null: false
    t.text "state", null: false
    t.text "zip_code", null: false
    t.text "country", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "active_storage_attachments", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "alerts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "detail"
    t.boolean "status"
    t.integer "to_user"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "alert_type", limit: 50
    t.index ["alert_type", "to_user"], name: "alert_type"
  end

  create_table "assets", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "context"
    t.integer "viewable_id"
    t.string "viewable_type"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.integer "attachment_size"
    t.integer "position"
    t.string "type"
    t.datetime "attachment_updated_at", precision: nil
    t.index ["viewable_id", "viewable_type"], name: "viewable_id"
  end

  create_table "au_images", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "au_post_id"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.datetime "attachment_updated_at", precision: nil
    t.string "context", limit: 50
    t.text "detail"
    t.integer "position"
  end

  create_table "au_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "au_code"
    t.string "title"
    t.string "e_category_id", limit: 100
    t.string "store_category_id", limit: 100
    t.string "store_category_id2", limit: 100
    t.text "description"
    t.string "post_state", limit: 150, null: false
    t.boolean "status", null: false
    t.float "fixed_price"
    t.float "auction_price"
    t.string "item_id", limit: 150
    t.integer "auction_count", null: false
    t.string "auction_id", limit: 150
    t.timestamp "auction_date"
    t.float "shipping_cost_1"
    t.float "shipping_add_cost_1"
    t.float "shipping_cost_2"
    t.float "shipping_add_cost_2"
    t.float "intl_shipping_cost_1"
    t.float "intl_shipping_add_cost_1"
    t.float "intl_shipping_cost_2"
    t.float "intl_shipping_add_cost_2"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "board_pins", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "board_id", null: false
    t.integer "pinterest_id", null: false
    t.string "board_name"
    t.string "board_type"
  end

  create_table "boards", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "board_type"
  end

  create_table "bssets", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "context"
    t.integer "viewable_id"
    t.string "viewable_type"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.integer "attachment_size"
    t.integer "position"
    t.string "type"
    t.datetime "attachment_updated_at", precision: nil
  end

  create_table "clother_products", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code"
    t.float "base_price"
    t.float "sell_price"
    t.string "name"
    t.boolean "status", default: false, null: false
    t.integer "quantity", default: 0
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "comments", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.integer "poster_id", null: false
    t.integer "post_id", null: false
    t.boolean "copy_to_product"
    t.boolean "status"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["post_id"], name: "post"
  end

  create_table "conversations", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.text "en_name"
  end

  create_table "customers", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.text "address"
    t.boolean "status"
    t.string "email"
    t.string "destination_country", limit: 100
    t.string "state", limit: 25
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "customers_orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "customer_id"
    t.integer "order_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["customer_id"], name: "customer"
    t.index ["order_id"], name: "order"
  end

  create_table "daily_sums", id: false, charset: "utf8mb3", force: :cascade do |t|
    t.integer "id", null: false
    t.integer "yday", null: false
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "documents", id: :integer, charset: "latin1", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "data_file_name", collation: "utf8mb3_general_ci"
    t.string "data_content_type"
    t.integer "data_file_size"
    t.integer "documentable_id"
    t.string "documentable_type", limit: 150
    t.string "context"
  end

  create_table "e_post_histories", id: false, charset: "utf8mb3", force: :cascade do |t|
    t.integer "id", null: false
    t.text "e_post_id"
    t.integer "daily_sum_id", null: false
    t.integer "hit_count", null: false
    t.integer "yday", null: false
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "e_post_plans", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "e_post_id"
    t.boolean "status", null: false
    t.string "post_state", limit: 100, null: false
    t.string "post_type", limit: 150, null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "e_postbks", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "title"
    t.text "description"
    t.string "combo_code", limit: 25
    t.string "color", limit: 50, null: false
    t.text "picUrl"
    t.integer "e_product_property_id"
    t.integer "group_pattern_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "e_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "title"
    t.string "e_category_id", limit: 100
    t.string "store_category_id", limit: 100
    t.string "store_category_id2", limit: 100
    t.text "description"
    t.string "e_post_type"
    t.string "post_state", limit: 150, null: false
    t.string "default_color"
    t.text "main_url"
    t.text "picUrl"
    t.integer "product_id"
    t.string "product_code"
    t.integer "group_pattern_id"
    t.string "group_pattern_code"
    t.integer "site_id"
    t.float "fixed_price"
    t.float "auction_price"
    t.string "item_id", limit: 150
    t.string "auction_id", limit: 150
    t.integer "auction_count"
    t.integer "fixed_view"
    t.string "auction_state", limit: 150, null: false
    t.timestamp "auction_date"
    t.float "shipping_cost_1"
    t.float "shipping_add_cost_1"
    t.float "shipping_cost_2"
    t.float "shipping_add_cost_2"
    t.float "intl_shipping_cost_1"
    t.float "intl_shipping_add_cost_1"
    t.float "intl_shipping_cost_2"
    t.float "intl_shipping_add_cost_2"
    t.datetime "re_active_at", precision: nil
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["e_post_type"], name: "e_post_type"
    t.index ["group_pattern_code"], name: "group_partern_code"
    t.index ["group_pattern_id"], name: "group_partern_id"
    t.index ["item_id"], name: "item_id"
    t.index ["post_state"], name: "state"
    t.index ["product_id"], name: "product_id"
  end

  create_table "e_product_types", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "store_category"
    t.string "name"
    t.string "category"
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "e_products", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "code"
    t.integer "title"
    t.boolean "auto_reactive", null: false
    t.string "state", limit: 50, null: false
    t.float "base_price"
    t.text "picUrl"
    t.integer "quantity"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "e_store_product_types", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "category"
    t.string "name"
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "employees", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.string "detail"
    t.string "full_name"
    t.integer "base_salary"
    t.integer "plus_salary"
    t.integer "minus_salary"
    t.string "id_number"
    t.boolean "is_clothing", null: false
    t.boolean "is_cutting"
    t.boolean "is_report"
    t.boolean "is_processing_pattern"
    t.integer "partner_id"
    t.string "address"
    t.string "hand_phone"
    t.boolean "is_designer"
    t.text "image_link"
    t.boolean "status"
    t.string "group_name", limit: 100
    t.boolean "is_property_store"
    t.boolean "is_photo_store"
    t.boolean "is_pattern_store"
  end

  create_table "epack_orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "order_id"
    t.boolean "is_vnpost"
    t.string "pack_type", limit: 100
    t.string "tracking_id", limit: 250
    t.string "state", limit: 250
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "et_post_histories", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "et_post_id"
    t.integer "view_count", null: false
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "et_post_keywords", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "et_post_id", null: false
    t.integer "keyword_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["et_post_id"], name: "et_post_id"
    t.index ["keyword_id"], name: "keyword_id"
  end

  create_table "et_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.boolean "status", null: false
    t.string "title"
    t.integer "post_id"
    t.text "keywords"
    t.integer "images"
    t.text "main_url"
    t.integer "product_id"
    t.string "product_code"
    t.integer "group_pattern_id"
    t.string "group_pattern_code"
    t.float "fixed_price"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "etsy_order_lines", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "day"
    t.string "s_day", null: false
    t.integer "quantity", null: false
    t.integer "month"
    t.integer "year"
    t.datetime "paid_date", precision: nil
    t.integer "transaction_id"
    t.string "sku", limit: 250
    t.integer "etsy_post_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "etsy_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "title"
    t.text "description"
    t.string "sku"
    t.integer "quantity"
    t.text "tag"
    t.integer "order_count"
    t.text "main_url"
    t.boolean "is_ads"
    t.string "sale_type", limit: 50
    t.integer "relist"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "facebook_photos", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "facebook_post_id", null: false
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.integer "attachment_size"
    t.string "uploaded_at"
    t.timestamp "created_at"
    t.datetime "attachment_updated_at", precision: nil
  end

  create_table "facebook_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "title"
    t.string "code", limit: 100
    t.string "facebook_type", limit: 100
    t.string "state", limit: 100
    t.text "description", size: :long, collation: "utf8mb4_vietnamese_ci"
    t.datetime "post_date", precision: nil
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "follow_shop_histories", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "follow_shop_id"
    t.integer "follow", null: false
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "follow_shops", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "link"
    t.string "shop_name", limit: 100
    t.string "follow_type", limit: 100
    t.integer "follow_count", null: false
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "funds", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "fund_type", limit: 25
    t.string "status", limit: 15
    t.integer "value", null: false
    t.integer "order_id"
    t.boolean "is_outsite"
    t.integer "created_by"
    t.text "description"
    t.datetime "fund_date", precision: nil
    t.integer "day"
    t.integer "month"
    t.integer "year"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["created_by", "status", "id"], name: "created_by"
    t.index ["created_by", "year", "day"], name: "created_by_2"
    t.index ["created_by", "year", "month"], name: "month"
  end

  create_table "gmails", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "phone_id"
    t.string "email", limit: 20, null: false
  end

  create_table "group_pattern_images", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "group_pattern_id"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.datetime "attachment_updated_at", precision: nil
    t.string "context", limit: 50
    t.text "detail"
    t.integer "position"
  end

  create_table "group_patterns", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "hs_code"
    t.text "title"
    t.string "code", limit: 100, null: false
    t.string "group_size"
    t.text "techniques"
    t.float "base_price1"
    t.float "base_price"
    t.float "working_price"
    t.integer "ebay_category_id"
    t.float "sell_price"
    t.float "fixed_price"
    t.integer "et_post_count"
    t.float "auction_price"
    t.text "short_des"
    t.text "long_des"
    t.string "state", limit: 100
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "group_type_code", limit: 100
  end

  create_table "group_types", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "code", limit: 100
    t.string "unit", limit: 100
    t.integer "cost"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "gtins", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code"
    t.string "product_code"
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["code"], name: "g_code"
    t.index ["product_code"], name: "code"
    t.index ["status", "product_code"], name: "status"
  end

  create_table "horn_order_lines", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "horn_order_id"
    t.integer "horn_product_id"
    t.integer "quantity"
    t.float "sell_price"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "horn_orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "horn_packing_id"
    t.float "base_price"
    t.text "name"
    t.string "title"
    t.integer "quantity"
    t.string "hs_code"
    t.string "epacket_code", limit: 150
    t.string "epacket_id", limit: 150
    t.float "shipping_fee"
    t.text "address"
    t.string "destination_country"
    t.text "address_1"
    t.string "address_city"
    t.string "address_state"
    t.string "address_zipcode"
    t.string "phone", limit: 100
    t.string "ioos_number", limit: 100
    t.text "comment"
    t.string "tracking_id", limit: 250
    t.string "state", null: false
    t.integer "packing_id"
    t.boolean "vnship", null: false
    t.integer "year", null: false
    t.integer "month", null: false
    t.text "order_link"
    t.integer "day", null: false
    t.integer "yday"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "horn_pack_orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.integer "year", null: false
    t.integer "month", null: false
    t.integer "day", null: false
    t.integer "yday"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "horn_packings", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "state", null: false
    t.integer "total_order", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "horn_products", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code"
    t.float "base_price"
    t.float "sell_price"
    t.string "name"
    t.text "description"
    t.text "keywords"
    t.text "product_size"
    t.string "base_code", limit: 50, null: false
    t.text "sub_code"
    t.float "length"
    t.float "width"
    t.integer "no_prong"
    t.boolean "status", default: false, null: false
    t.integer "quantity", default: 0
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "keywords", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "m_links", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "link"
    t.string "link_type", limit: 100
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "mfacebooks", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "phone_id"
    t.boolean "status"
    t.integer "rate"
    t.string "facebook_type", limit: 150
    t.text "facebook_link"
    t.string "facebook_id", limit: 250
    t.text "name", null: false
  end

  create_table "new_e_post_variations", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "variation_type", limit: 150
    t.string "variation1_name", limit: 150
    t.string "variation1_value", limit: 150
    t.string "variation2_name", limit: 150
    t.string "variation2_value", limit: 150
    t.integer "new_e_post_id"
    t.text "main_url"
    t.string "group_partern_code"
    t.string "product_code"
    t.float "price"
    t.string "variation1_system_value"
    t.integer "group_partern_id"
    t.text "picUrl"
  end

  create_table "order_lines", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "order_id"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.string "attachment_size"
    t.integer "product_id"
    t.integer "group_pattern_id"
    t.float "sell_price"
    t.integer "quantity"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["order_id", "product_id"], name: "order"
    t.index ["product_id", "order_id"], name: "product"
  end

  create_table "orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "weight"
    t.text "name"
    t.string "title"
    t.text "note"
    t.integer "quantity"
    t.string "hs_code"
    t.string "epacket_code", limit: 150
    t.string "epacket_id", limit: 150
    t.float "shipping_fee"
    t.text "address"
    t.string "source"
    t.string "ioos_number"
    t.text "chat_link"
    t.text "facebook_link"
    t.string "pay_for"
    t.integer "created_id"
    t.integer "process_id"
    t.timestamp "pay_date"
    t.integer "pay_day"
    t.integer "pay_month"
    t.integer "pay_year"
    t.timestamp "ordered_at"
    t.boolean "status"
    t.string "process_state"
    t.string "email"
    t.string "phone", limit: 150
    t.string "tracking_id", limit: 250
    t.integer "packing_id"
    t.string "tracking_state"
    t.integer "renew_count"
    t.boolean "reorder", null: false
    t.boolean "is_vnpost"
    t.integer "account_id"
    t.string "destination_country", limit: 100
    t.text "address_1"
    t.text "address_2"
    t.string "address_city"
    t.string "address_state"
    t.string "address_zipcode", limit: 100
    t.text "address_3"
    t.text "comment"
    t.string "tracking_status", limit: 100
    t.string "state", limit: 25, null: false
    t.integer "year", null: false
    t.integer "month", null: false
    t.integer "day", null: false
    t.integer "yday"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.text "image_link"
    t.index ["created_at"], name: "created_at"
    t.index ["destination_country"], name: "country"
    t.index ["email"], name: "email"
    t.index ["name"], name: "name", length: 150
    t.index ["process_id", "state"], name: "process_id"
    t.index ["process_state"], name: "process_state"
    t.index ["state"], name: "state"
    t.index ["status"], name: "status"
    t.index ["year", "month", "destination_country"], name: "year_month_country"
  end

  create_table "other_shop_daily_solds", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "day"
    t.integer "month"
    t.integer "year"
    t.integer "sold"
    t.text "link", null: false
    t.text "img_link"
    t.text "etsy_id", null: false
    t.text "title", null: false
    t.integer "other_shop_id", null: false
    t.string "shop_name"
    t.index ["other_shop_id", "year", "month"], name: "other shop"
  end

  create_table "other_shop_daily_statistics", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "sold"
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.integer "other_shop_id", null: false
    t.string "shop_name"
    t.index ["other_shop_id", "year", "month", "day"], name: "Other shop"
  end

  create_table "other_shop_histories", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "other_shop_id", null: false
    t.integer "sale", null: false
    t.integer "day", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["other_shop_id", "year", "month", "day"], name: "other_shop"
  end

  create_table "other_shop_post_collections", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name"
    t.integer "frequency"
    t.integer "other_shop_post_id", null: false
    t.integer "other_shop_id", null: false
    t.string "other_shop_name"
    t.index ["other_shop_id"], name: "Other Shop"
    t.index ["other_shop_post_id"], name: "other_shop_post"
  end

  create_table "other_shop_posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "link", null: false
    t.text "img_link"
    t.integer "total_collection"
    t.string "mino_code", limit: 150
    t.text "etsy_id", null: false
    t.text "title", null: false
    t.integer "other_shop_id", null: false
    t.string "shop_name"
    t.index ["other_shop_id"], name: "other_shop"
  end

  create_table "other_shop_solds", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "img_link"
    t.text "etsy_id", null: false
    t.text "title", null: false
    t.integer "other_shop_id", null: false
    t.integer "sold"
    t.string "shop_name"
    t.index ["id"], name: "shop_id"
  end

  create_table "other_shops", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "link"
    t.string "shop_name", limit: 100
    t.string "shop_type"
    t.string "country"
    t.boolean "important"
    t.integer "sale_count", null: false
    t.boolean "status", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "owner_order_phones", id: false, charset: "utf8mb3", force: :cascade do |t|
    t.integer "id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "phone_name", limit: 250, null: false
    t.integer "owner_order_id"
    t.string "product_code", limit: 250, null: false
  end

  create_table "owner_orders", id: false, charset: "utf8mb3", force: :cascade do |t|
    t.integer "id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "buy_counter"
    t.datetime "buy_date", precision: nil
    t.string "product_code", limit: 250, null: false
    t.text "link", null: false
    t.string "post_type", limit: 250, null: false
  end

  create_table "packings", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.string "state", limit: 150, null: false
    t.datetime "updated_at", precision: nil
    t.integer "order_count", null: false
    t.string "packing_id", limit: 50
  end

  create_table "phones", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "name", limit: 20, null: false
    t.boolean "status"
  end

  create_table "photos", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.string "code", limit: 150
    t.string "link"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.integer "attachment_size"
    t.string "uploaded_at"
    t.timestamp "created_at"
    t.datetime "attachment_updated_at", precision: nil
  end

  create_table "pin_links", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "link"
    t.integer "pinterest_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["pinterest_id"], name: "pinterest"
  end

  create_table "pins", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "board_id", null: false
    t.integer "photo_id", null: false
    t.string "name"
  end

  create_table "pinterests", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code", limit: 25
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "posts", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.integer "poster_id", null: false
    t.integer "to_user_id"
    t.integer "refer_product_id"
    t.boolean "copy_to_product"
    t.boolean "status"
    t.string "state", limit: 25
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["poster_id"], name: "poster"
    t.index ["refer_product_id"], name: "refer_product"
    t.index ["to_user_id"], name: "to_user"
  end

  create_table "posts_users", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "post_id"
    t.integer "user_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["post_id"], name: "post"
    t.index ["user_id"], name: "user"
  end

  create_table "pre_order_lines", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "pre_order_id"
    t.integer "product_id"
    t.integer "quantity"
    t.text "product_description"
    t.text "detail"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "pre_orders", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "name"
    t.text "address"
    t.string "source"
    t.text "chat_link"
    t.text "facebook_link"
    t.text "product_code"
    t.float "price"
    t.timestamp "ordered_at"
    t.string "phone", limit: 150
    t.string "tracking_id", limit: 30
    t.string "destination_country", limit: 100
    t.string "state", limit: 25
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "pre_pattern_images", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "pre_pattern_id"
    t.string "context", limit: 25
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.datetime "attachment_updated_at", precision: nil
  end

  create_table "pre_pattern_lines", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "pattern_state"
    t.string "property_state"
    t.string "photo_state"
    t.text "comment"
    t.boolean "is_system"
    t.string "comment_type", limit: 150
    t.integer "pre_pattern_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "pre_patterns", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "code", limit: 100
    t.string "fabrics"
    t.text "techniques"
    t.text "description"
    t.integer "group_partern_id"
    t.integer "assign_id"
    t.string "pattern_state"
    t.string "property_state"
    t.string "photo_state"
    t.string "state"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.float "fabric_90"
    t.float "fabric_115"
    t.float "fabric_137"
    t.float "fabric_150"
    t.boolean "is_remake"
  end

  create_table "product_images", id: :integer, charset: "utf8mb3", options: "ENGINE=MyISAM", force: :cascade do |t|
    t.integer "product_id"
    t.boolean "is_base"
    t.string "attachment_content_type"
    t.string "attachment_file_name"
    t.integer "attachment_size"
    t.string "uploaded_at"
    t.string "type"
    t.datetime "attachment_updated_at", precision: nil
    t.index ["product_id"], name: "product_id"
  end

  create_table "product_items", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "product_id"
    t.string "state"
    t.text "image_link"
    t.integer "checked_by"
    t.integer "stored_by"
    t.integer "cutting_employee_task_detail_id"
    t.integer "clothing_employee_task_detail_id"
    t.integer "order_id"
    t.integer "bigbox_id"
    t.boolean "is_processing_pattern"
    t.boolean "printed"
    t.boolean "status"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "clothing_id"
    t.integer "repairs"
    t.index ["clothing_employee_task_detail_id", "order_id"], name: "clothing_task"
    t.index ["clothing_id", "status", "state"], name: "clothing_id"
    t.index ["cutting_employee_task_detail_id"], name: "cutting_task"
    t.index ["order_id"], name: "order_id"
    t.index ["product_id", "status"], name: "product_id"
    t.index ["state"], name: "state", length: 10
    t.index ["status", "state"], name: "status"
  end

  create_table "products", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "code"
    t.float "owner_price"
    t.float "base_price"
    t.float "sell_price"
    t.string "item_id", limit: 150
    t.string "name"
    t.string "product_color"
    t.text "description"
    t.boolean "status", default: false, null: false
    t.integer "group_pattern_id"
    t.integer "quantity"
    t.integer "min_quantity", default: 0
    t.text "sources"
    t.integer "weight"
    t.float "height"
    t.float "width"
    t.string "color", limit: 100
    t.float "length"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["code"], name: "code2"
    t.index ["group_pattern_id", "code"], name: "group_partern_id", length: { code: 50 }
    t.index ["status", "code"], name: "code"
    t.index ["status", "code"], name: "product_group", length: { code: 50 }
    t.index ["status", "id"], name: "status_id"
  end

  create_table "report_details", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "report_overview_id", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.string "report_type"
    t.string "product_code"
    t.integer "quantity", null: false
    t.integer "order_quantity", null: false
    t.text "detail"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "report_overviews", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.integer "month", null: false
    t.integer "year", null: false
    t.string "report_type"
    t.integer "base_quantity", null: false
    t.integer "set_quantity", null: false
    t.float "ship_price"
    t.float "base_price"
    t.integer "order_quantity", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "roles", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "s_configs", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.text "auth_token"
    t.string "app_id"
    t.string "cert_id"
    t.string "dev_id", null: false
    t.string "paypal_email"
    t.float "add_clother_price"
    t.float "add_sleeping_bag_price"
    t.float "add_box_price"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "sub_funds", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name"
    t.string "fund_type", limit: 25
    t.string "status", limit: 15
    t.integer "value"
    t.integer "created_by"
    t.string "description"
    t.timestamp "fund_date", default: -> { "CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP" }, null: false
    t.integer "month"
    t.integer "year"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "trackings", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "name", limit: 15, null: false
    t.integer "order_id"
    t.string "image_link"
    t.boolean "status"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "users", id: :integer, charset: "utf8mb3", force: :cascade do |t|
    t.string "login"
    t.string "email"
    t.string "crypted_password"
    t.string "password_salt"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "role_id"
    t.string "role", limit: 150
    t.integer "employee_id"
    t.boolean "active", default: false, null: false
    t.string "persistence_token"
    t.string "single_access_token"
    t.string "perishable_token"
    t.integer "login_count", default: 0
    t.integer "failed_login_count"
    t.datetime "last_request_at", precision: nil
    t.string "current_login_ip"
    t.string "last_login_ip"
    t.datetime "current_login_at", precision: nil
    t.datetime "last_login_at", precision: nil
    t.text "password_digest"
    t.index ["login"], name: "login"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
end
