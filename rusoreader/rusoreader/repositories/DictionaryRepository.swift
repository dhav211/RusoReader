import GRDB
import Foundation

// A repository for grabbing, adding, and managing words that user has clicked on and previously studied in exercises
class DictionaryRepository {
    let databaseManager: DatabaseManager
    
    static let defaultScore = 6.0

    init(databaseManager: DatabaseManager) {
        self.databaseManager = databaseManager
    }

    /// The total number of entries added to the dictionary
    var count: Int {
        do {
            return try databaseManager.userDataQueue.read { db in
                return try DatabaseDictionaryWord.fetchCount(db)
            }
        } catch {
            return 0
        }
    }


    /// Add the word's id to the dictionary, if it's already in the dictionary we will increase the times clicked and possibly increase the repetition score if clicked more than 3 times
    /// - Parameters:
    ///   - wordId: The ID of the word clicked, must be the ID from the standard Word dictionary
    ///   - score: Set initial score, defaults to 3.0
    ///   - timesClicked: Set the inital times clicked, defaults to 1
    ///   - timesAppeared: Set the times the user has encountered the word in exercises, defaults to 0
    ///   - firstSeen: Set the first time the user clicked on the word, defaults to todays date
    ///   - lastSeen: Set the last time the user has seen the word word in exercises or clicking on, defaults to todays date
    ///   - dueDate: Set the date the spaced repetition algorithim will choose the word, defaults to tomorrows date
    func addWord(by wordId: Int,
        timesClicked: Int = 1,
        timesAppeared: Int = 0,
        firstSeen: Date = Date.now,
        lastSeen: Date = Date.now,
        dueDate: Date = Date.now + TimeInterval(60 * 60 * 24) // This adds one day initially
    ) {
        do {
            
            if wordId <= 0 {
                return
            }

            try databaseManager.userDataQueue.write { db in
                if var previousEntry = try getDatabaseEntry(by: Int64(wordId), from: db) {
                    previousEntry.times_clicked += 1
                    previousEntry.last_seen = Date.now
                    if previousEntry.times_clicked > 3 {
                        previousEntry.score += 1.0
                    }
                    try previousEntry.update(db)
                } else {
                    var newEntry = DatabaseDictionaryWord(
                        id: Int64(wordId),
                        score: Self.defaultScore,
                        times_clicked: Int64(timesClicked),
                        times_appeared: Int64(timesAppeared),
                        first_seen: firstSeen,
                        last_seen: lastSeen,
                        due_date: dueDate
                    )
                    try newEntry.insert(db)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }

    /// Add an group of words to the dictionary by an array of ids
    /// - Parameter ids:
    func addWords(by ids: [Int]) {
        do {
            if ids.isEmpty { return } 
            let idSet = Set(ids.lazy.map { Int64($0) })

            try databaseManager.userDataQueue.write { db in
                for id in idSet {
                    if try !isWordAdded(by: id, from: db) {
                        var newEntry = DatabaseDictionaryWord(
                            id: id,
                            score: 3.0,
                            times_clicked: 0,
                            times_appeared: 0,
                            first_seen: Date.now,
                            last_seen: Date.now,
                            due_date: Date.now + TimeInterval(60 * 60 * 1)
                        )
                        try newEntry.insert(db)
                    }
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }
    
    /// Find the word in the dictionary based upon its ID
    /// - Parameter wordId: The id of the word we are searching for
    /// - Returns: A dictionary entry based upon the word id, if the ID doesn't exisit in the dictionary this will return nil
    func find(by wordId: Int) -> DictionaryEntry? {
        do {
            return try databaseManager.userDataQueue.read { db in
                if let dbEntry = try getDatabaseEntry(by: Int64(wordId), from: db) {
                    return DictionaryEntry(
                        wordId: Int(dbEntry.id),
                        firstSeen: dbEntry.first_seen,
                        lastSeen: dbEntry.last_seen,
                        dueForReview: dbEntry.due_date,
                        score: Float(dbEntry.score),
                        timesClicked: Int(dbEntry.times_clicked),
                        timesAppeared: Int(dbEntry.times_appeared)
                    )
                }
                return nil
            }
        } catch {
            return nil
        }
    }

    /// Returns every entry found in the dictionary regardless of any score or dates
    /// - Returns: Every entry in the database
    func getAll() -> [DictionaryEntry] {
        do {
            return try databaseManager.userDataQueue.read { db in
                return try DatabaseDictionaryWord.fetchAll(db).map { dbEntry in
                    return DictionaryEntry(
                        wordId: Int(dbEntry.id),
                        firstSeen: dbEntry.first_seen,
                        lastSeen: dbEntry.last_seen,
                        dueForReview: dbEntry.due_date,
                        score: Float(dbEntry.score),
                        timesClicked: Int(dbEntry.times_clicked),
                        timesAppeared: Int(dbEntry.times_appeared)
                    )
                }
            }
        } catch {
            print("Error: \(error)")
            return []
        }
    }
    
    /// Grab random words from dictionary with limit
    /// - Parameter limit: Number of words fetched, defaults to 5
    /// - Returns: A random array of words from the dictionary
    func getRandom(_ limit: Int = 5) -> [DictionaryEntry] {
        do {
            return try databaseManager.userDataQueue.read { db in
                try DatabaseDictionaryWord
                    .order(sql: "RANDOM()")
                    .limit(limit)
                    .fetchAll(db)
                    .map { dbEntry in
                        DictionaryEntry(
                            wordId: Int(dbEntry.id),
                            firstSeen: dbEntry.first_seen,
                            lastSeen: dbEntry.last_seen,
                            dueForReview: dbEntry.due_date,
                            score: Float(dbEntry.score),
                            timesClicked: Int(dbEntry.times_clicked),
                            timesAppeared: Int(dbEntry.times_appeared))
                }
            }
        } catch {
            print("Error: \(error)")
            return []
        }
    }
    
    /// Compare a list of word ids against the dictionary and return only the ones already present
    /// - Parameter wordIds: The ids to check against the dictionary
    /// - Returns: The subset of `wordIds` that already exist in the dictionary
    func compareAddedIds(wordIds: [Int]) async -> [Int] {
        do {
            return try await databaseManager.userDataQueue.read { db in
                try wordIds.filter { try isWordAdded(by: Int64($0), from: db) }
            }
        } catch {
            return []
        }
    }
    
    /// Grab 5 never before seen words from the dictionary
    /// - Parameter limit: Number of words fetched, defaults to 5
    /// - Returns: An array of words random never before seen in exercises
    func getNeverBeforeSeenWords(_ limit: Int = 5) -> [DictionaryEntry] {
        do {
            return try databaseManager.userDataQueue.read { db in
                try DatabaseDictionaryWord
                    .filter(DatabaseDictionaryWord.Columns.timesAppeared == 0)
                    .order(sql: "RANDOM()")
                    .limit(limit)
                    .fetchAll(db)
                    .map { dbEntry in
                        DictionaryEntry(
                            wordId: Int(dbEntry.id),
                            firstSeen: dbEntry.first_seen,
                            lastSeen: dbEntry.last_seen,
                            dueForReview: dbEntry.due_date,
                            score: Float(dbEntry.score),
                            timesClicked: Int(dbEntry.times_clicked),
                            timesAppeared: Int(dbEntry.times_appeared)
                        )
                }
            }
        } catch {
            print("Error: \(error)")
            return []
        }
    }
    
    /// Find all words that are marked for overdue and should be on exercises
    /// - Returns: All overdue words in dictionary
    func getAllDueWords() -> [DictionaryEntry] {
        do {
            return try databaseManager.userDataQueue.read { db in
                try DatabaseDictionaryWord
                    .filter(DatabaseDictionaryWord.Columns.dueDate < Date.now)
                    .fetchAll(db)
                    .map { dbEntry in
                        DictionaryEntry(
                            wordId: Int(dbEntry.id),
                            firstSeen: dbEntry.first_seen,
                            lastSeen: dbEntry.last_seen,
                            dueForReview: dbEntry.due_date,
                            score: Float(dbEntry.score),
                            timesClicked: Int(dbEntry.times_clicked),
                            timesAppeared: Int(dbEntry.times_appeared)
                        )
                }
            }
        } catch {
            print("Error: \(error)")
            return []
        }
    }
    
    /// Finds and categorizes dictionary entries to create the word stats pages
    /// - Returns: Dictionary entry with the category as the key and the values are the word ids associated with that category
    func getWordStatEntryIDs() async -> [String:[Int64]] {
        do {
            return try await databaseManager.userDataQueue.read { db in
                var entries = [String:[Int64]]()
                
                entries["recentlyDiscovered"] = try DatabaseDictionaryWord
                    .filter { $0.timesAppeared == 0 }
                    .order(DatabaseDictionaryWord.Columns.firstSeen.desc)
                    .limit(5)
                    .fetchAll(db)
                    .map { $0.id }
                
                entries["recentlyExercised"] = try DatabaseDictionaryWord
                    .filter { $0.timesAppeared > 0 }
                    .order(DatabaseDictionaryWord.Columns.lastSeen.desc)
                    .limit(5)
                    .fetchAll(db)
                    .map { $0.id }
                
                entries["weakest"] = try DatabaseDictionaryWord
                    .filter { $0.score < Self.defaultScore }
                    .order(DatabaseDictionaryWord.Columns.score.asc)
                    .limit(5)
                    .fetchAll(db)
                    .map { $0.id }

                return entries
            }
        } catch {
            print("Error: \(error)")
            return [String:[Int64]]()
        }
    }

    /// Remove all entries from the database, will mostly be used for testing purposes
    func clear() {
        do {
            try databaseManager.userDataQueue.write { db in
                let entries = try DatabaseDictionaryWord.fetchAll(db)

                for entry in entries {
                    try entry.delete(db)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }

    func updateScore(for wordId: Int, by amount: Double) {
        do {
            try databaseManager.userDataQueue.write { db in
                if var entry = try getDatabaseEntry(by: Int64(wordId), from: db) {
                    entry.score = max(0.0, entry.score + amount)
                    try entry.update(db)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }

    func increaseTimesAppeared(for wordId: Int) {
        do {
            try databaseManager.userDataQueue.write { db in
                if var entry = try getDatabaseEntry(by: Int64(wordId), from: db) {
                    entry.times_appeared += 1
                    try entry.update(db)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }

    func update(word: Word, scoreChangeAmount: Double = 0, newDueDate: Date = Date.now + TimeInterval(60 * 60 * 24)) {
        do {
            try databaseManager.userDataQueue.write { db in
                if var entry = try getDatabaseEntry(by: Int64(word.id), from: db) {
                    entry.score = max(0.0, entry.score + scoreChangeAmount)
                    entry.due_date = newDueDate
                    entry.times_appeared += 1
                    try entry.update(db)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }

    private func getDatabaseEntry(by wordId: Int64, from db: Database) throws -> DatabaseDictionaryWord? {
        return try DatabaseDictionaryWord.fetchOne(db, id: wordId)
    }

    private func getEntry(by wordId: Int64, from db: Database) throws -> DictionaryEntry? {
        if let dbEntry = try DatabaseDictionaryWord.fetchOne(db, id: wordId) {
            return DictionaryEntry(
                wordId: Int(dbEntry.id),
                firstSeen: dbEntry.first_seen,
                lastSeen: dbEntry.last_seen,
                dueForReview: dbEntry.due_date,
                score: Float(dbEntry.score),
                timesClicked: 1,
                timesAppeared: 0
            )
        }
        return nil
    }

    private func isWordAdded(by wordId: Int64, from db: Database) throws -> Bool {
        if let _ = try DatabaseDictionaryWord.fetchOne(db, id: wordId) {
            return true
        }
        return false
    }
}
