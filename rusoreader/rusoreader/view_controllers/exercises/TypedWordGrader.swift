protocol TypedWordGrader {
    func grade(answer:String, wordForm: WordForm, stems: [String]) -> [ExerciseResult.Grade]
}

extension TypedWordGrader {
    func grade(answer:String, wordForm: WordForm, stems: [String]) -> [ExerciseResult.Grade] {
        let splitForms = wordForm.bare.split(separator: ",").map({ return $0.replacingOccurrences(of: "ё", with: "е") })
        
        var results = [ExerciseResult.Grade]()
        
        for stem in stems {
            for splitForm in splitForms {
                // first we will isolate the ending of the word as this is what this exercise is testing
                guard let endingIndex = splitForm.index(splitForm.startIndex, offsetBy: stem.count, limitedBy: splitForm.endIndex) else {
                    //return ExerciseResult(word: word, grade: .error, score: 0)
                    results.append(.error)
                    continue
                }
                let ending = splitForm[endingIndex..<splitForm.endIndex]
                
                if !answer.hasSuffix(ending) {
                    //return ExerciseResult(word: word, grade: .incorrect, score: 1)
                    results.append(.incorrect)
                    continue
                }
                
                // now we will check the stem, in this exercise its not as important so we can be a letter or two off depending on word length
                let checkableStem = String(answer[answer.startIndex..<answer.index(answer.endIndex, offsetBy: -ending.count)])
                let grade: ExerciseResult.Grade = {
                    let differenceTolerance = max(stem.count / 10, 1)
                    let difference = StringComparasion.compare(stem, checkableStem)
                    
                    // an exact match is considered correct with full points
                    if difference == 0 {
                        return .correct
                        // if it's within tolerance points are still rewarded but let the user know they weren't fully correct
                    } else if difference > 0 && difference <= differenceTolerance {
                        return .almost
                        // out of tolerance means the exercise was wrong, points will be affected and user must try again
                    } else {
                        return .incorrect
                    }
                }()
                
                results.append(grade)
            }
        }
        
        return results
    }
}
