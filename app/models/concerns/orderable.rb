module Orderable
  extend ActiveSupport::Concern

  module ClassMethods
    def join_table_for_order
      "Branch#{self.name}".constantize
    end

    def set_order(group_id, group=:branch_id, elements)
      elements.map!(&:to_i)
      target        = self.name.foreign_key.to_sym #:game_id or :sub_category_id
      current_order = get_order(group_id, group).where(target => elements).select(:id, target)

      if current_order.as_json.count < self.all.count
        missing_elements = elements - current_order.as_json.map{|x| x["#{target}"]}
        missing_elements.map!{ |element| join_table_for_order.new(group => group_id, target => element) }
        join_table_for_order.import missing_elements
        current_order = get_order(group_id, group).where(target => elements).select(:id, target)
      end

      update_array = []
      current_order.each do |branch_game|
        branch_game.position = elements.rindex(branch_game.send(target)) + 1
        update_array << branch_game
      end
      join_table_for_order.import update_array, on_duplicate_key_update: [:position]
    end

    def initialize_default_orders(branch_id=nil)
      target    = self.name.foreign_key.to_sym
      to_insert = []
      self.all.each_with_index do |element, index|
        bt = join_table_for_order.where(branch_id: branch_id).where(target => element.id).first_or_initialize
        bt.position = index + 1
        to_insert << bt
      end
      join_table_for_order.import to_insert, on_duplicate_key_update: [:position]
    end

    def get_order_string(id=nil, group=:branch_id)
      target = self.name.foreign_key.to_sym
      get_order(id, group).collect{ |bt| bt.send(target) }.join(',')
    end
  end
end
