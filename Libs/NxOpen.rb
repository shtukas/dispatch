class NxOpens

    # NxOpens::interactivelyIssueNewOrNull()
    def self.interactivelyIssueNewOrNull()
        description = LucilleCore::askQuestionAnswerAsString("description: ")
        return nil if description == ""
        uuid = SecureRandom.uuid
        engine = Engine::interactivelyBuildEngineOrNull()
        Items::init(uuid)
        Items::setAttribute(uuid, "unixtime", Time.new.to_i)
        Items::setAttribute(uuid, "datetime", Time.new.utc.iso8601)
        Items::setAttribute(uuid, "description", description)
        Items::setAttribute(uuid, "engine", engine)
        Items::setAttribute(uuid, "mikuType", "NxOpen")
        item = Items::itemOrNull(uuid)
        item
    end

    # ----------------------
    # Data

    # NxOpens::icon()
    def self.icon()
        "⛵️"
    end

    # NxOpens::toString(item)
    def self.toString(item)
        "#{NxOpens::icon()} #{item["description"]}#{Engine::suffix(item).green}"
    end

    # NxOpens::listingItems()
    def self.listingItems()
        Items::mikuType("NxOpen")
    end
end
