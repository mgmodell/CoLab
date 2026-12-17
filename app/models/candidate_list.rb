# frozen_string_literal: true

class CandidateList < ApplicationRecord
  belongs_to :user, inverse_of: :candidate_lists, optional: true
  belongs_to :group, inverse_of: :candidate_lists, optional: true
  belongs_to :bingo_game, inverse_of: :candidate_lists
  has_many :candidates, inverse_of: :candidate_list,
                        dependent: :destroy,
                        autosave: true
  has_many :concepts, through: :candidates
  has_one :course, through: :bingo_game

  belongs_to :current_candidate_list, class_name: 'CandidateList', optional: true
  has_many :archived_candidate_lists, class_name: 'CandidateList',
                                      foreign_key: :current_candidate_list_id

  accepts_nested_attributes_for :candidates

  delegate :reviewed, to: :bingo_game, prefix: true

  before_save :cull_candidates

  def get_concepts
    concepts.to_a.uniq
  end

  def percent_completed
    expected_count_local = expected_count
    expected_count_local.zero? ? 0 : 100 * [candidates.completed.count,expected_count_local].min / expected_count_local
  end

  def performance
    performance = 0
    if bingo_game.reviewed
      if cached_performance.nil?
        candidates.joins( :candidate_feedback, :concept ).completed
                  .group( :concept ).maximum( 'candidate_feedbacks.credit' )
                  .each do | concept_max |
                    performance += concept_max[1]
        end
        expected_count_local = expected_count
        max_performance = expected_count_local * 100 # 100 because the maximum credit is 100
        performance = expected_count_local.zero? ? 0 : [performance, max_performance].min / expected_count_local
        self.cached_performance = performance
        save
      end
      performance = cached_performance
    end
    performance
  end

  def expected_count
    if is_group
      bingo_game.required_terms_for_contributors( contributor_count )
    else
      bingo_game.individual_count
    end
  end

  def status
    if bingo_game.reviewed
      performance
    else
      percent_completed
    end
  end

  delegate :end_date, :name, :reviewed, to: :bingo_game

  def others_requested_help
    requested_count = 0

    if bingo_game.group_option?
      tentative_group = self.group ||= bingo_game.project.group_for_user( user )
      if bingo_game.group_option? && tentative_group.present?
        tentative_group.users.each do | member_user |
          requested_count += 1 if bingo_game.candidate_list_for_user( member_user ).group_requested
        end
      end
      tentative_group.nil? ? 0 : requested_count.to_f / tentative_group.users.count
    else
      false
    end
  end

  private

  def cull_candidates
    candidates.each do | candidate |
      candidate.delete unless candidate.term? || candidate.definition?
    end
  end
end
