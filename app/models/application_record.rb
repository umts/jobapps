# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  scope :fuzzy_match, lambda { |query, *columns_or_nodes|
    return if query.blank? || columns.blank?

    nodes = columns_or_nodes.map { |node| node.is_a?(Arel::Predications) ? node : arel_table[node] }
    query.split.inject(self) do |rel, term|
      pattern = "%#{term}%"
      some_node_matches_term = nodes.map { |node| node.matches(pattern) }
                                    .inject { |matches_prev, matches_next| matches_prev.or matches_next }
      rel.merge where(some_node_matches_term)
    end
  }
end
