class Donations

    # Donations::interactivelySelectDonationTargetIdOrNull()
    def self.interactivelySelectDonationTargetIdOrNull()
        targets = Items::items().select{|item| item["engine"] }
        target = LucilleCore::selectEntityFromListOfEntitiesOrNull("donation target", targets, lambda{|item| PolyFunctions::toString(item) })
        return nil if target.nil?
        target["uuid"]
    end

    # Donations::suffix(item)
    def self.suffix(item)
        return "" if item["donation-1829"].nil?
        target = Items::itemOrNull(item["donation-1829"])
        return "" if target.nil?
        " (d: #{target["description"]})".yellow
    end
end
