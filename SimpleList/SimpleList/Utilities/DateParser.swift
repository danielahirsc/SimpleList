import Foundation

struct ParsedTask {
    let cleanedText: String
    let dueDate: Date?
}

class DateParser {
    static let shared = DateParser()
    
    private init() {}
    
    func parseDate(from text: String) -> ParsedTask {
        let lowercasedText = text.lowercased()
        var cleanedText = text
        var dueDate: Date? = nil
        
        // Today
        if lowercasedText.contains("today") {
            dueDate = Calendar.current.startOfDay(for: Date())
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["today"])
        }
        
        // Tomorrow
        else if lowercasedText.contains("tomorrow") {
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            dueDate = Calendar.current.startOfDay(for: tomorrow)
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["tomorrow"])
        }
        
        // This weekend
        else if lowercasedText.contains("this weekend") || lowercasedText.contains("weekend") {
            dueDate = getNextWeekend()
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["this weekend", "weekend"])
        }
        
        // Next week
        else if lowercasedText.contains("next week") {
            let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date()) ?? Date()
            dueDate = Calendar.current.startOfDay(for: nextWeek)
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["next week"])
        }
        
        // This week
        else if lowercasedText.contains("this week") {
            let endOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.end ?? Date()
            dueDate = Calendar.current.startOfDay(for: endOfWeek)
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["this week"])
        }
        
        // Next month
        else if lowercasedText.contains("next month") {
            let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
            dueDate = Calendar.current.startOfDay(for: nextMonth)
            cleanedText = removeDateKeywords(from: cleanedText, keywords: ["next month"])
        }
        
        // Specific day patterns
        else if let dayMatch = extractDayPattern(from: lowercasedText) {
            dueDate = dayMatch.date
            cleanedText = removeDateKeywords(from: cleanedText, keywords: [dayMatch.keyword])
        }
        
        return ParsedTask(cleanedText: cleanedText.trimmingCharacters(in: .whitespacesAndNewlines), dueDate: dueDate)
    }
    
    private func removeDateKeywords(from text: String, keywords: [String]) -> String {
        var result = text
        for keyword in keywords {
            result = result.replacingOccurrences(of: keyword, with: "", options: .caseInsensitive)
        }
        return result
    }
    
    private func getNextWeekend() -> Date {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        
        // Saturday is 7, Sunday is 1
        let daysUntilSaturday = weekday == 7 ? 0 : 7 - weekday
        let saturday = calendar.date(byAdding: .day, value: daysUntilSaturday, to: today) ?? today
        return calendar.startOfDay(for: saturday)
    }
    
    private func extractDayPattern(from text: String) -> (date: Date, keyword: String)? {
        let calendar = Calendar.current
        let today = Date()
        
        let dayPatterns = [
            ("monday", 2), ("tuesday", 3), ("wednesday", 4), ("thursday", 5),
            ("friday", 6), ("saturday", 7), ("sunday", 1)
        ]
        
        for (day, weekday) in dayPatterns {
            if text.contains(day) {
                let currentWeekday = calendar.component(.weekday, from: today)
                var daysToAdd = weekday - currentWeekday
                
                // If the day has passed this week, get next week's occurrence
                if daysToAdd <= 0 {
                    daysToAdd += 7
                }
                
                let targetDate = calendar.date(byAdding: .day, value: daysToAdd, to: today) ?? today
                return (calendar.startOfDay(for: targetDate), day)
            }
        }
        
        return nil
    }
    
    func formatDueDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = Date()
        
        if calendar.isDate(date, inSameDayAs: today) {
            return "Today"
        }
        
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        if calendar.isDate(date, inSameDayAs: tomorrow) {
            return "Tomorrow"
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    func isOverdue(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dueDate = calendar.startOfDay(for: date)
        return dueDate < today
    }
    
    func isDueToday(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date, inSameDayAs: Date())
    }
} 