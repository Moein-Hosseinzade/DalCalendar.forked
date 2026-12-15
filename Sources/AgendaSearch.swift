import Foundation

enum AgendaSearchCategory: CaseIterable, Hashable {
    case event, task, observance

    init(_ kind: ItemKind) { self = kind == .event ? .event : .task }
}

struct AgendaSearchResult: Identifiable {
    enum ID: Hashable {
        case item(UUID)
        case series(calendar: String, identifier: String)
        case observance(fa: String, en: String, region: String?)
    }

    let id: ID
    let category: AgendaSearchCategory
    let day: CivilDay
    let title: String
    let alternateTitle: String?
    let completed: Bool
    private let searchNames: [String]

    init(id: ID, category: AgendaSearchCategory, day: CivilDay, title: String, alternateTitle: String? = nil, completed: Bool = false) {
        self.id = id
        self.category = category
        self.day = day
        self.title = title
        self.alternateTitle = alternateTitle
        self.completed = completed
        self.searchNames = [title, alternateTitle].compactMap { $0.map(normalizeSearchText) }
    }

    init(item: AgendaItem, day: CivilDay) {
        let id: ID
        if let link = item.apple, let series = link.seriesIdentifier ?? (link.recurring ? link.identifier : nil) {
            id = .series(calendar:link.calendarID,identifier:series)
        } else {
            id = .item(item.id)
        }
        self.init(id:id,category:.init(item.kind),day:day,title:item.title,completed:item.done)
    }

    func matches(_ query: String) -> Bool { searchNames.contains { $0.contains(query) } }
}

enum AgendaSearch {
    static func dateRange(around today: CivilDay) -> ClosedRange<CivilDay> {
        let calendar = CivilDay.calendar(.gregorian)
        let start = calendar.date(byAdding:.year,value:-1,to:today.noon).map { CivilDay($0) } ?? today.adding(-365)
        let end = calendar.date(byAdding:.year,value:1,to:today.noon).map { CivilDay($0) } ?? today.adding(365)
        return start...end
    }

    static func results(query: String, categories: Set<AgendaSearchCategory>, today: CivilDay, zone: TimeZone,
                        local: [AgendaItem], external: [AgendaSearchResult], observances: [AgendaSearchResult], defaultSkip: Bool) -> [AgendaSearchResult] {
        let needle = normalizeSearchText(query)
        guard !needle.isEmpty, !categories.isEmpty else { return [] }
        let range = dateRange(around:today)
        var matches = (external + observances).filter { categories.contains($0.category) && $0.matches(needle) }
        for item in local where categories.contains(.init(item.kind)) && normalizeSearchText(item.title).contains(needle) {
            if let rule = item.rule {
                let padding = item.start == nil ? 0 : 2
                let first = max(range.lowerBound,item.date.adding(-padding))
                let last = min(range.upperBound,rule.through?.adding(padding) ?? range.upperBound)
                if let match = preferredDay(today:today,first:first,last:last,find:{ day in
                    item.occurrence(displayedOn:day,zone:zone,defaultSkip:defaultSkip)
                }) {
                    matches.append(.init(item:match.value,day:match.day))
                }
            } else {
                matches.append(.init(item:item,day:item.displayedDay(zone)))
            }
        }
        // A future occurrence is useful for planning. A past occurrence is shown if the series has ended.
        var seen = Set<AgendaSearchResult.ID>()
        return matches.sorted { a, b in
            if a.day != b.day {
                let aUpcoming = a.day >= today
                let bUpcoming = b.day >= today
                if aUpcoming != bUpcoming { return aUpcoming }
                return aUpcoming ? a.day < b.day : a.day > b.day
            }
            return a.title.localizedStandardCompare(b.title) == .orderedAscending
        }.filter { seen.insert($0.id).inserted }
    }

    private static func preferredDay<T>(today: CivilDay, first: CivilDay, last: CivilDay, find: (CivilDay) -> T?) -> (day: CivilDay, value: T)? {
        var day = max(today,first)
        while day <= last {
            if let value = find(day) { return (day,value) }
            day = day.adding(1)
        }
        day = min(today.adding(-1),last)
        while day >= first {
            if let value = find(day) { return (day,value) }
            day = day.adding(-1)
        }
        return nil
    }

    static func observances(in range: ClosedRange<CivilDay>, categories: Set<OccasionCategory>, regions: Set<String>) -> [AgendaSearchResult] {
        guard !categories.isEmpty || !regions.isEmpty else { return [] }
        var found: [AgendaSearchResult] = []
        func append(_ fa: String, _ en: String, region: String?, day: CivilDay) {
            let id = AgendaSearchResult.ID.observance(fa:fa,en:en,region:region)
            let suffix = region.map { " (\($0))" } ?? ""
            found.append(.init(id:id,category:.observance,day:day,title:en + suffix,alternateTitle:fa + suffix))
        }
        var day = range.lowerBound
        while day <= range.upperBound {
            if !categories.isEmpty {
                for value in occasions(day) where categories.contains(value.category) {
                    append(value.fa,value.en,region:nil,day:day)
                }
            }
            if !regions.isEmpty {
                for value in regionalHolidays(day,regions:regions) {
                    append(value.fa,value.en,region:value.region,day:day)
                }
            }
            day = day.adding(1)
        }
        return found
    }
}
