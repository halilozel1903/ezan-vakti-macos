import Foundation

/// The places to choose from: the districts of Istanbul, and the other 80 provinces of Türkiye.
enum Places {
    static let districts = [
        "Adalar", "Arnavutköy", "Ataşehir", "Avcılar", "Bağcılar", "Bahçelievler", "Bakırköy", "Başakşehir", "Bayrampaşa",
        "Beşiktaş", "Beykoz", "Beylikdüzü", "Beyoğlu", "Büyükçekmece", "Çatalca", "Çekmeköy", "Esenler", "Esenyurt",
        "Eyüpsultan", "Fatih", "Gaziosmanpaşa", "Güngören", "Kadıköy", "Kağıthane", "Kartal", "Küçükçekmece", "Maltepe",
        "Pendik", "Sancaktepe", "Sarıyer", "Silivri", "Sultanbeyli", "Sultangazi", "Şile", "Şişli", "Tuzla", "Ümraniye",
        "Üsküdar", "Zeytinburnu",
    ]

    static let provinces = [
        "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Aksaray", "Amasya", "Ankara", "Antalya", "Ardahan", "Artvin",
        "Aydın", "Balıkesir", "Bartın", "Batman", "Bayburt", "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa",
        "Çanakkale", "Çankırı", "Çorum", "Denizli", "Diyarbakır", "Düzce", "Edirne", "Elazığ", "Erzincan", "Erzurum",
        "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkâri", "Hatay", "Iğdır", "Isparta", "İzmir",
        "Kahramanmaraş", "Karabük", "Karaman", "Kars", "Kastamonu", "Kayseri", "Kilis", "Kırıkkale", "Kırklareli",
        "Kırşehir", "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Mardin", "Mersin", "Muğla", "Muş", "Nevşehir",
        "Niğde", "Ordu", "Osmaniye", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop", "Sivas", "Şanlıurfa", "Şırnak",
        "Tekirdağ", "Tokat", "Trabzon", "Tunceli", "Uşak", "Van", "Yalova", "Yozgat", "Zonguldak",
    ]

    /// The names that contain the text. "isparta" also finds Isparta, and "sisli" finds Şişli.
    static func matching(_ text: String, in names: [String]) -> [String] {
        let term = folded(text.trimmingCharacters(in: .whitespaces))
        return term.isEmpty ? names : names.filter { folded($0).contains(term) }
    }

    /// The name as it is in the lists, when a map writes it in another way.
    static func known(_ name: String, in names: [String]) -> String? {
        names.first { folded($0) == folded(name) }
    }

    /// The address to look up on the map.
    static func address(of name: String) -> String {
        districts.contains(name) ? "\(name), İstanbul, Türkiye" : "\(name), Türkiye"
    }

    /// Turkish has two letters i, and the other marks can be hard to type on a foreign keyboard.
    private static func folded(_ text: String) -> String {
        text.lowercased(with: Locale(identifier: "tr_TR"))
            .replacingOccurrences(of: "ı", with: "i")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "tr_TR"))
    }
}

/// What the app shows until someone chooses a place.
enum DefaultLocation {
    static let district = "Avcılar"
    static let latitude = 40.981196
    static let longitude = 28.723092
}
