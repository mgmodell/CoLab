# frozen_string_literal: true

require 'test_helper'

class CandidateListTest < ActiveSupport::TestCase
  test 'performance averages concept credits and caps at 100' do
    assert_equal 75, calculated_performance( [100, 50], 2 )
    assert_equal 50, calculated_performance( [100], 2 )
    assert_equal 100, calculated_performance( [100, 100, 100], 2 )
    assert_equal 0, calculated_performance( [], 2 )
    assert_equal 0, calculated_performance( [], 0 )
  end

  test 'unreviewed performance is zero' do
    list = CandidateList.new( bingo_game: BingoGame.new( reviewed: false ), cached_performance: 75 )

    assert_equal 0, list.performance
  end

  private

  def calculated_performance( credits, expected_count )
    list = CandidateList.new( bingo_game: BingoGame.new( reviewed: true ) )
    relation = Object.new
    relation.define_singleton_method( :joins ) { | *_args | self }
    relation.define_singleton_method( :completed ) { self }
    relation.define_singleton_method( :group ) { | *_args | self }
    relation.define_singleton_method( :maximum ) { | *_args | credits.each_with_index.to_h { | credit, index | [index, credit] } }
    list.define_singleton_method( :candidates ) { relation }
    list.define_singleton_method( :expected_count ) { expected_count }
    list.define_singleton_method( :save ) { true }

    result = list.performance
    assert_equal result, list.performance
    result
  end
end
