# frozen_string_literal: true

class ClearCandidateListPerformanceCache < ActiveRecord::Migration[8.1]
  def up
    execute 'UPDATE candidate_lists SET cached_performance = NULL WHERE cached_performance IS NOT NULL'
  end

  def down
  end
end
