
import SwiftUI

// MARK: - Destination Model

struct Destination: Identifiable {
    let id = UUID()
    let name: String
    let category: String
    let location: String
    let image: String
    let tag: String
    let description: String
}

// MARK: - Discover Screen

struct DiscoverView: View {

    var onBack: () -> Void = {}

    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var favorites: Set<UUID> = []
    @State private var selectedPlace: Destination?
    @State private var showFavorites = false

    private let categories = [
        "All", "Attractions", "Food", "Nature"
    ]

    // Sample destinations for the current prototype

    @State private var destinations = [
        Destination(
            name: "Eiffel Tower",
            category: "Attractions",
            location: "Champ de Mars",
            image: "eiffel_tower",
            tag: "Must see",
            description: "Discover one of the most iconic landmarks in Paris and enjoy beautiful views of the city."
        ),
        Destination(
            name: "Café de Flore",
            category: "Food",
            location: "Saint-Germain",
            image: "cafe_de_flore",
            tag: "Local icon",
            description: "Enjoy a classic Parisian coffee experience in one of the city's most famous cafés."
        ),
        Destination(
            name: "Jardin du Luxembourg",
            category: "Nature",
            location: "6th arrondissement",
            image: "luxembourg_garden",
            tag: "Relax",
            description: "Take a peaceful walk through beautiful gardens, fountains and green spaces in the heart of Paris."
        )
    ]

    // MARK: - Search and Filtering

    private var filteredDestinations: [Destination] {
        destinations.filter { place in
            let matchesCategory =
                selectedCategory == "All" ||
                place.category == selectedCategory

            let matchesSearch =
                searchText.isEmpty ||
                place.name.localizedCaseInsensitiveContains(searchText) ||
                place.location.localizedCaseInsensitiveContains(searchText) ||
                place.category.localizedCaseInsensitiveContains(searchText)

            let matchesFavorites =
                !showFavorites || favorites.contains(place.id)

            return matchesCategory &&
                matchesSearch &&
                matchesFavorites
        }
    }

    // MARK: - Main Layout

    var body: some View {
        VStack(spacing: 0) {
            header

            Divider()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    searchBar
                    categoryFilters

                    VStack(alignment: .leading, spacing: 8) {
                        Text("CURATED FOR YOU")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.5)
                            .foregroundStyle(AppColors.coral)

                        HStack {
                            Text(showFavorites ? "Saved places" : "Paris favorites")
                                .font(.system(size: 26, weight: .medium))

                            Spacer()

                            Text("\(filteredDestinations.count) places")
                                .font(.caption)
                                .foregroundStyle(AppColors.muted)
                        }
                    }
                    .padding(.top, 12)

                    if filteredDestinations.isEmpty {
                        ContentUnavailableView(
                            "No places found",
                            systemImage: "magnifyingglass",
                            description: Text("Try a different search or category.")
                        )
                    }

                    ForEach(filteredDestinations) { place in
                        destinationCard(place)
                    }
                }
                .padding(20)
            }
        }
        .foregroundStyle(AppColors.darkTeal)
        .background(AppColors.cream)
        .sheet(item: $selectedPlace) { place in
            detailView(place)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("EXPLORE PARIS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(AppColors.coral)

                Text("Discover places")
                    .font(.system(size: 24, weight: .medium))
            }

            Spacer()

            Button {
                showFavorites.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                    Text("\(favorites.count)")
                        .font(.caption.bold())
                }
                .foregroundStyle(AppColors.coral)
                .padding(12)
                .background(AppColors.softPink.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .buttonStyle(.plain)
        .padding(20)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColors.teal)

            TextField("Search places in Paris", text: $searchText)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColors.muted)
                }
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppColors.muted.opacity(0.3))
        }
    }

    
    // MARK: - Category Filters

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button {
                        // Reset other filters when selecting a category
                        searchText = ""
                        showFavorites = false
                        selectedCategory = category
                    } label: {
                        Text(category)
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .foregroundStyle(
                                selectedCategory == category
                                ? Color.white : AppColors.muted
                            )
                            .background(
                                selectedCategory == category
                                ? AppColors.teal : Color.white
                            )
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Destination Image

    private func destinationImage(_ place: Destination) -> some View {
        GeometryReader { geometry in
            if UIImage(named: place.image) != nil {
                Image(place.image)
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()
            } else {
                ZStack {
                    categoryColor(place.category).opacity(0.45)

                    Image(systemName:
                        place.category == "Food" ? "cup.and.saucer.fill" :
                        place.category == "Nature" ? "leaf.fill" :
                        "building.columns.fill"
                    )
                    .font(.system(size: 55))
                    .foregroundStyle(AppColors.darkTeal)
                }
            }
        }
    }

    // MARK: - Destination Card

    private func destinationCard(_ place: Destination) -> some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                destinationImage(place)
                    .frame(height: 175)
                    .clipped()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedPlace = place
                    }

                HStack {
                    Text(place.category)
                        .font(.system(size: 11, weight: .bold))
                        .padding(10)
                        .background(categoryColor(place.category))
                        .clipShape(Capsule())

                    Spacer()

                    Button {
                        toggleFavorite(place)
                    } label: {
                        Image(systemName:
                            favorites.contains(place.id)
                            ? "heart.fill" : "heart"
                        )
                        .font(.system(size: 21))
                        .foregroundStyle(
                            favorites.contains(place.id)
                            ? Color.white : AppColors.coral
                        )
                        .frame(width: 44, height: 44)
                        .background(
                            favorites.contains(place.id)
                            ? AppColors.coral : Color.white
                        )
                        .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
            }

            Button {
                selectedPlace = place
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(place.name)
                            .font(.system(size: 19, weight: .medium))

                        Label(place.location, systemImage: "mappin")
                            .font(.caption)
                            .foregroundStyle(AppColors.muted)
                    }

                    Spacer()

                    Text(place.tag)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppColors.teal)
                        .padding(10)
                        .background(AppColors.mint.opacity(0.4))
                        .clipShape(Capsule())
                }
                .padding(16)
            }
            .buttonStyle(.plain)
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Destination Details

    private func detailView(_ place: Destination) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                destinationImage(place)
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                Text(place.category.uppercased())
                    .font(.caption.bold())
                    .tracking(1.5)
                    .foregroundStyle(AppColors.coral)

                Text(place.name)
                    .font(.largeTitle.bold())

                Label(place.location, systemImage: "mappin.circle")
                    .foregroundStyle(AppColors.muted)

                Divider()

                Text("About this place")
                    .font(.title2.bold())

                Text(place.description)
                    .lineSpacing(6)

                Button {
                    toggleFavorite(place)
                } label: {
                    Label(
                        favorites.contains(place.id)
                        ? "Remove from favorites" : "Save to favorites",
                        systemImage: "heart"
                    )
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .background(AppColors.coral)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                Button("Back to Discover") {
                    selectedPlace = nil
                }
                .foregroundStyle(AppColors.teal)
                .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .foregroundStyle(AppColors.darkTeal)
        .presentationBackground(AppColors.cream)
        .presentationDragIndicator(.visible)
    }

    // MARK: - Helper Functions

    private func toggleFavorite(_ place: Destination) {
        if favorites.contains(place.id) {
            favorites.remove(place.id)
        } else {
            favorites.insert(place.id)
        }
    }

    private func categoryColor(_ category: String) -> Color {
        switch category {
        case "Attractions":
            return AppColors.yellow
        case "Food":
            return AppColors.coral
        default:
            return AppColors.mint
        }
    }
}

#Preview {
    DiscoverView()
}
