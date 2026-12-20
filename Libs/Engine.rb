class Engine

    # Engine::interactivelyBuildEngineOrNull()
    def self.interactivelyBuildEngineOrNull()
        hours = LucilleCore::askQuestionAnswerAsString("daily hours (empty for no engine): ")
        return nil if hours == ""
        hours = [hours.to_f, 0.25].max
        {
            "type"  => "daily commitment",
            "hours" => hours
        }
    end

    # Engine::engineToString(item, engine)
    def self.engineToString(item, engine)
        return "" if engine.nil? or engine["type"] != "daily commitment"
        rt = BankDerivedData::recoveredAverageHoursPerDay(item["uuid"])
        objectiveHours = engine["hours"]
        percentage = 100 * rt.to_f/objectiveHours
        "(daily commitment: #{"%.2f" % percentage.to_i} % of #{objectiveHours} hours)"
    end

    # Engine::suffix(item)
    def self.suffix(item)
        return "" if item["engine"].nil?
        " #{Engine::engineToString(item, item["engine"])}"
    end

    # Engine::shouldShow(item, engine)
    def self.shouldShow(item, engine)
        rt = BankDerivedData::recoveredAverageHoursPerDay(item["uuid"])
        objectiveHours = engine["hours"]
        rt < objectiveHours
    end
end
