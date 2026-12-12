class FrontPage

    # -----------------------------------------
    # Data

    # FrontPage::canBeDefault(item)
    def self.canBeDefault(item)
        return false if TmpSkip1::isSkipped(item)
        return true  if NxBalls::itemIsRunning(item)
        return false if item["mikuType"] == "DesktopTx1"
        true
    end

    # FrontPage::isInterruption(item)
    def self.isInterruption(item)
        item["interruption"]
    end

    # FrontPage::toString2(store, item, canBeDefault)
    def self.toString2(store, item, canBeDefault)
        return nil if item.nil?

        if item["mikuType"] == "ListingDirectiveSeparation" then
            return ["         -- ^ sorted ---------------------"]
        end

        store.register(item, canBeDefault)
        storePrefix = "(#{store.prefixString()})"
        strings = []

        str = "#{storePrefix} #{PolyFunctions::toString(item)}#{UxPayloads::suffixString(item)}#{NxBalls::nxballSuffixStatusIfRelevant(item)}#{Domains::suffix(item)}#{DoNotShowUntil::suffix(item)}"
        if TmpSkip1::isSkipped(item) then
            str = str.yellow
        end
        if !DoNotShowUntil::isVisible(item) then
            str = str.yellow
        end
        if NxBalls::itemIsActive(item) then
            str = str.green
        end
        if NxBalls::itemIsRunning(item) then
            str = str.green
        end
        strings << str

        subtasks = Items::mikuType("NxSubtask")
                    .select{|x| x["targetuuid"] == item["uuid"] }
        subtasks.each{|subtask|
            store.register(subtask, false)
            storePrefix = "(#{store.prefixString()})"
            str = "#{storePrefix}    ➤ (subtask) #{subtask["description"]}"
            strings << str
        }

        strings
    end

    # -----------------------------------------
    # Ops

    # FrontPage::isAccessible(item)
    def self.isAccessible(item)
        if item["payload-37"] and item["payload-37"]["mikuType"] == "Dx8Unit" then
            if Config::instanceId() == "Lucille26-pascal-honore" then
                # We don't do Dx8Units on Lucille26
                return false
            end
        end
        true
    end

    # FrontPage::itemsForListingOrdered()
    def self.itemsForListingOrdered()
        domain = Domains::decideDomainUsingTheInstanceId()

        items = [
            NxDirectives::listingItems(),
            Waves::listingItemsInterruption(),
            NxPriorities::listingItems(),
            Anniversaries::listingItems(),
            Desktop::listingItems(),
            NxNotifications::listingItems(),
            NxCounters::listingItems(),
            Waves::listingItemsNonInterruption(),
            NxOndates::listingItems(),
            NxBackups::listingItems(),
            NxOpens::listingItems(),
            NxTasks::listingItems()
        ]
            .flatten
            .select {|item| DoNotShowUntil::isVisible(item) }
            .select {|item| FrontPage::isAccessible(item) }
            .select {|item| item["domain"].nil? or item["domain"] == domain }

        is1, is2 = items.partition{|item| item["listpos39"] and item["listpos39"]["date"] == CommonUtils::today() }
        is1 = is1.sort_by{|item| item["listpos39"]["position"] }
        is1 + is2
    end

    # FrontPage::displayListing(initialCodeTrace)
    def self.displayListing(initialCodeTrace)

        if CommonUtils::catalystTraceCode() != initialCodeTrace then
            puts "Code change detected"
            exit
        end

        BufferIn::import()

        NxNotifications::pickup()

        if Config::isAlexandra() then
            if (Time.new.to_i - XCache::getOrDefaultValue("e1450d85-3f2b-4c3c-9c57-5e034361e8d6", "0").to_i) > 86400 then
                Operations::globalMaintenance()
                XCache::set("e1450d85-3f2b-4c3c-9c57-5e034361e8d6", Time.new.to_i)
            end
        end

        GuDependabotAlerts::process()

        system('clear')

        puts ""

        t1 = Time.new.to_f

        store = ItemStore.new()

        items = FrontPage::itemsForListingOrdered()
        sorted, nonsorted = items.partition{|item| ListPos39::hasACurrentPosition(item) }

        separation = (lambda {|sorted|
            if sorted.size > 0 then
                {
                    "mikuType" => "ListingDirectiveSeparation"
                }
            else
                nil
            end
        }).call(sorted)

        items = (NxBalls::activeItems() + sorted + [separation] + items).compact
        items = CommonUtils::removeDuplicateObjectsOnAttribute(items, "uuid")

        available_height = CommonUtils::screenHeight()-5

        items.each{|item|
            next if available_height <= 0
            strings = FrontPage::toString2(store, item, FrontPage::canBeDefault(item))
            strings.each{|str|
                puts str
                available_height = available_height - str.lines.count
            }
        }

        t2 = Time.new.to_f
        renderingTime = t2-t1
        if renderingTime > 0.5 then
            puts "rendering time: #{renderingTime.round(3)} seconds".red
        end

        input = LucilleCore::askQuestionAnswerAsString("> ")
        if input == "exit" then
            return
        end

        CommandsAndInterpreters::interpreter(input, store)
    end

    # FrontPage::main()
    def self.main()
        initialCodeTrace = CommonUtils::catalystTraceCode()
        loop {
            Operations::privateGardenManagement()
            FrontPage::displayListing(initialCodeTrace)
        }
    end
end
