import Foundation

/// Recherche tolérante : insensible à la casse, aux accents et à la ponctuation, sur le nom et les alias.
public enum ExerciseSearch {
    public static func normalize(_ text: String) -> String {
        text
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "fr_FR"))
            .map { $0.isLetter || $0.isNumber ? $0 : " " }
            .reduce(into: "") { $0.append($1) }
            .split(separator: " ")
            .joined(separator: " ")
    }

    /// Vrai si chaque mot de la requête apparaît dans le nom ou un alias.
    public static func matches(query: String, name: String, aliases: [String] = []) -> Bool {
        let tokens = normalize(query).split(separator: " ")
        guard !tokens.isEmpty else { return true }
        let haystack = normalize(([name] + aliases).joined(separator: " "))
        return tokens.allSatisfy { haystack.contains($0) }
    }

    /// Pertinence pour trier les résultats : nom commençant par la requête, puis nom contenant, puis alias.
    public static func rank(query: String, name: String) -> Int {
        let q = normalize(query)
        let n = normalize(name)
        if n.hasPrefix(q) { return 0 }
        if n.contains(q) { return 1 }
        return 2
    }
}
