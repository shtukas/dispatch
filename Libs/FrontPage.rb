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
            return [item["line"]]
        end

        store.register(item, canBeDefault)
        storePrefix = "(#{store.prefixString()})"
        strings = []

        str = "#{storePrefix} #{PolyFunctions::toString(item)}#{UxPayloads::suffixString(item)}#{NxBalls::nxballSuffixStatusIfRelevant(item)}#{Donations::suffix(item)}#{DoNotShowUntil::suffix(item)}"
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

    # FrontPage::itemsForListingOrdered_v1()
    def self.itemsForListingOrdered_v1()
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

        is1, is2 = items.partition{|item| item["listpos39"] and item["listpos39"]["date"] == CommonUtils::today() }
        is1 = is1.sort_by{|item| item["listpos39"]["position"] }
        is1 + is2
    end

    # FrontPage::itemsForListingOrdered_v2()
    def self.itemsForListingOrdered_v2()

        block0 = [
            Anniversaries::listingItems(),
            NxDirectives::listingItems(),
            Waves::listingItemsInterruption(),
            Desktop::listingItems(),
            NxPriorities::listingItems(),
            NxNotifications::listingItems(),
        ].flatten

        blocks = []
        blocks << {
            "account" => "19348FD5-8E11-455A-8F1F-2D40A6AB582B",
            "name" => "waves+",
            "rtTarget" => 1.5,
            "items" => lambda {
                [
                    {
                        "uuid" => "11a12507-fe28-41c3-a1ba-2226988a0fd4",
                        "mikuType" => "ListingDirectiveSeparation",
                        "line" => "         -- waves(+) -----------------------"
                    },
                    NxBackups::listingItems(),
                    NxCounters::listingItems(),
                    Waves::listingItemsNonInterruption(),
                ]
                .flatten
                .map{|item|
                    item[":blockname:"] = "waves+"
                    item[":blockaccount:"] = "19348FD5-8E11-455A-8F1F-2D40A6AB582B"
                    item
                }
            }
        }
        blocks << {
            "account" => "F18E1946-92BE-4F44-B090-C56385939FB6",
            "name" => "ondate",
            "rtTarget" => 2,
            "items" => lambda {
                [
                    {
                        "uuid" => "ecda77bb-fbb0-441e-9955-0d5ffeb71c94",
                        "mikuType" => "ListingDirectiveSeparation",
                        "line" => "         -- ondates ------------------------"
                    },
                    NxOndates::listingItems(),
                ]
                .flatten
                .map{|item|
                    item[":blockname:"] = "ondate"
                    item[":blockaccount:"] = "F18E1946-92BE-4F44-B090-C56385939FB6"
                    item
                }
            }
        }

        blocks << {
            "account" => "B6FD142D-9D65-4025-AD94-21C105573D5D",
            "name" => "opens",
            "rtTarget" => 2,
            "items" => lambda {
                [
                    {
                        "uuid" => "7fafc4f0-7f85-432c-85a9-e8c61b5e5849",
                        "mikuType" => "ListingDirectiveSeparation",
                        "line" => "         -- opens --------------------------"
                    },
                    NxOpens::listingItems(),
                ]
                .flatten
                .map{|item|
                    item[":blockname:"] = "opens"
                    item[":blockaccount:"] = "B6FD142D-9D65-4025-AD94-21C105573D5D"
                    item
                }
            }
        }

        blocks << {
            "account" => "9DB2FC84-9A08-4962-9311-1E9439ED74E3",
            "name" => "tasks",
            "rtTarget" => 1,
            "items" => lambda {
                [
                    {
                        "uuid" => "749463df-8461-433c-838a-92cb683315b3",
                        "mikuType" => "ListingDirectiveSeparation",
                        "line" => "         -- tasks --------------------------"
                    },
                    NxTasks::listingItems(),
                ]
                .flatten
                .map{|item|
                    item[":blockname:"] = "tasks"
                    item[":blockaccount:"] = "9DB2FC84-9A08-4962-9311-1E9439ED74E3"
                    item
                }
            }
        }

        items = block0
        bitems = blocks
            .sort_by{|block| BankDerivedData::recoveredAverageHoursPerDay(block["account"]) }
            .map{|block| block["items"].call() }
            .flatten

        items = items + bitems

        items = items
            .select {|item| DoNotShowUntil::isVisible(item) }
            .select {|item| FrontPage::isAccessible(item) }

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

        items = FrontPage::itemsForListingOrdered_v2()
        sorted, nonsorted = items.partition{|item| ListPos39::hasACurrentPosition(item) }

        separation = (lambda {|sorted|
            if sorted.size > 0 then
                {
                    "mikuType" => "ListingDirectiveSeparation",
                    "line" => "         -- ^ sorted ---------------------"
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
            FrontPage::displayListing(initialCodeTrace)
        }
    end
end
