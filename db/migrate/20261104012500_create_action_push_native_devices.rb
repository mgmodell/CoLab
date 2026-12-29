# frozen_string_literal: true

class CreateActionPushNativeDevices < ActiveRecord::Migration[8.1]
  def up
    if connection.table_exists?( :action_push_native_devices )
      columns = connection.columns( :action_push_native_devices ).index_by( &:name )
      expected = {
        'name' => [:string, true],
        'platform' => [:string, false],
        'token' => [:string, false],
        'owner_type' => [:string, true],
        'owner_id' => [:integer, true],
        'created_at' => [:datetime, false],
        'updated_at' => [:datetime, false]
      }
      valid_columns = expected.all? do | name, ( type, nullable ) |
        column = columns[name]
        column && column.type == type && column.null == nullable
      end
      valid_index = connection.indexes( :action_push_native_devices ).any? do | index |
        index.columns == %w[owner_type owner_id] && !index.unique
      end
      valid_primary_key = connection.primary_key( :action_push_native_devices ) == 'id'
      unless valid_columns && valid_index && valid_primary_key
        raise ActiveRecord::MigrationError,
              'Existing action_push_native_devices table does not match the migration; inspect and reconcile it before migrating.'
      end

      return
    end

    create_table :action_push_native_devices do |t|
      t.string :name
      t.string :platform, null: false
      t.string :token, null: false
      t.belongs_to :owner, polymorphic: true, type: :integer
      t.timestamps
    end
  end

  def down
    drop_table :action_push_native_devices
  end
end
