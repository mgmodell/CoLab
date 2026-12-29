# frozen_string_literal: true

require 'test_helper'
require 'minitest/mock'
require Rails.root.join( 'db/migrate/20261104012500_create_action_push_native_devices' )

class CreateActionPushNativeDevicesTest < ActiveSupport::TestCase
  Column = Struct.new( :name, :type, :null )
  Index = Struct.new( :columns, :unique )

  def setup
    @migration = CreateActionPushNativeDevices.new
    @columns = [
      Column.new( 'name', :string, true ),
      Column.new( 'platform', :string, false ),
      Column.new( 'token', :string, false ),
      Column.new( 'owner_type', :string, true ),
      Column.new( 'owner_id', :integer, true ),
      Column.new( 'created_at', :datetime, false ),
      Column.new( 'updated_at', :datetime, false )
    ]
  end

  test 'creates the table when it is absent' do
    connection = Minitest::Mock.new
    connection.expect :table_exists?, false, [:action_push_native_devices]
    @migration.stub :connection, connection do
      @migration.stub :create_table, ->( name, &block ) { assert_equal :action_push_native_devices, name } do
        @migration.up
      end
    end
    connection.verify
  end

  test 'preserves a compatible existing table' do
    connection = existing_table( @columns, [Index.new( %w[owner_type owner_id] )] )
    @migration.stub :connection, connection do
      @migration.stub :create_table, ->( * ) { flunk 'table must not be recreated' } do
        @migration.up
      end
    end
    connection.verify
  end

  test 'rejects incompatible existing tables without modifying them' do
    [existing_table( @columns.reject { |column| column.name == 'token' },
                     [Index.new( %w[owner_type owner_id] )] ),
     existing_table( @columns, [] ),
     existing_table( @columns, [Index.new( %w[owner_type owner_id], true )] ),
     existing_table( @columns, [Index.new( %w[owner_type owner_id] )], 'other_id' )].each do | connection |
      @migration.stub :connection, connection do
        error = assert_raises( ActiveRecord::MigrationError ) { @migration.up }
        assert_includes error.message, 'inspect and reconcile'
      end
      connection.verify
    end
  end

  private

  def existing_table( columns, indexes, primary_key = 'id' )
    connection = Minitest::Mock.new
    connection.expect :table_exists?, true, [:action_push_native_devices]
    connection.expect :columns, columns, [:action_push_native_devices]
    connection.expect :indexes, indexes, [:action_push_native_devices]
    connection.expect :primary_key, primary_key, [:action_push_native_devices]
    connection
  end
end
