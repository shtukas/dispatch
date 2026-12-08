class Engine

    # Engine::types()
    def self.types()
        ["do and done", "read and done", "daily commitment"]
    end

    # Engine::interactivelySelectTypeOrNull()
    def self.interactivelySelectTypeOrNull()
        LucilleCore::selectEntityFromListOfEntitiesOrNull("type", Engine::types())
    end

    # Engine::interactivelySelectType()
    def self.interactivelySelectType()
        type = Engine::interactivelySelectTypeOrNull()
        return type if type
        Engine::interactivelySelectType()
    end

    # Engine::interactivelyBuildEngineOrNull()
    def self.interactivelyBuildEngineOrNull()
        type = Engine::interactivelySelectTypeOrNull()
        onlyOnDays = nil
        if LucilleCore::askQuestionAnswerAsBoolean("Do you want to limit to days ? ") then
            onlyOnDays = CommonUtils::interactivelySelectSomeDaysOfTheWeekLowercaseEnglish()
        end
        return nil if type.nil?
        if type == "do and done" then
            return {
                "type"  => "do and done",
                "onlyOnDays" => onlyOnDays
            }
        end
        if type == "read and done" then
            return {
                "type"  => "read and done",
                "onlyOnDays" => onlyOnDays
            }
        end
        if type == "daily commitment" then
            hours = LucilleCore::askQuestionAnswerAsString("daily hours: ").to_f
            hours = [hours, 0.25].max
            return {
                "type"  => "daily commitment",
                "hours" => hours,
                "onlyOnDays" => onlyOnDays
            }
        end
    end

    # Engine::engineToString(engine, item)
    def self.engineToString(engine, item)
        daysLimitation = ""
        if engine["onlyOnDays"] then
            daysLimitation = ", limited to some days"
        end
        if engine["type"] == "do and done" then
            return "(do and done#{daysLimitation})"
        end
        if engine["type"] == "read and done" then
            return "(read and done#{daysLimitation})"
        end
        if engine["type"] == "daily commitment" then
            rt = BankDerivedData::recoveredAverageHoursPerDay(item["uuid"])
            objectiveHours = engine["hours"]
            percentage = 100 * rt.to_f/objectiveHours
            return "(daily commitment: #{"%.2f" % percentage.to_i} % of #{objectiveHours} hours#{daysLimitation})"
        end
    end

    # Engine::suffix(item)
    def self.suffix(item)
        return "" if item["engine"].nil?
        " #{Engine::engineToString(item["engine"], item)}"
    end

    # Engine::shouldShowToday(engine, item)
    def self.shouldShowToday(engine, item)
        if engine["onlyOnDays"] then
            if !engine["onlyOnDays"].include?(CommonUtils::todayAsLowercaseEnglishWeekDayName()) then
                return false
            end
        end
        if engine["type"] == "do and done" then
            return true
        end
        if engine["type"] == "read and done" then
            return true
        end
        if engine["type"] == "daily commitment" then
            rt = BankDerivedData::recoveredAverageHoursPerDay(item["uuid"])
            objectiveHours = engine["hours"]
            return rt >= objectiveHours
        end
    end
end
