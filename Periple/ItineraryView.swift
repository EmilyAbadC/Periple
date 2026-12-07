import SwiftUI

// MARK: - Models

struct TripActivity: Identifiable, Codable {
    var id = UUID()
    var name: String
}

struct Trip: Identifiable, Codable {
    var id = UUID()
    var destination: String
    var startDate: Date
    var endDate: Date
    var vibe: String
    var activities: [TripActivity] = []
}

// MARK: - Itinerary Screen

struct ItineraryView: View {

    var onBack: () -> Void = {}

    @AppStorage("periple.savedTrip")
    private var savedTripData: Data = Data()

    @State private var trip: Trip?
    @State private var showCreateTrip = false
    @State private var showActivityEditor = false
    @State private var activityName = ""
    @State private var editingActivity: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                header

                VStack(alignment: .leading, spacing: 6) {
                    Text("✦ YOUR NEXT ADVENTURE")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(2)
                        .foregroundStyle(AppColors.coral)

                    Text("My itinerary")
                        .font(.system(size: 36, weight: .bold,
                                      design: .serif))

                    Text("Make every moment count.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.muted)
                }

                if let trip {
                    tripCard(trip)

                    HStack {
                        Text("Planned activities")
                            .font(.title3.bold())

                        Spacer()

                        Button {
                            editingActivity = nil
                            activityName = ""
                            showActivityEditor = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(AppColors.coral)
                        }
                    }

                    if trip.activities.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 35))
                                .foregroundStyle(AppColors.teal)

                            Text("Nothing planned yet")
                                .font(.headline)

                            Text("Add your first activity to get started.")
                                .font(.subheadline)
                                .foregroundStyle(AppColors.muted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(25)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }

                    ForEach(trip.activities) { activity in
                        activityCard(activity)
                    }

                    Button {
                        editingActivity = nil
                        activityName = ""
                        showActivityEditor = true
                    } label: {
                        HStack {
                            Image(systemName: "plus")
                            Text("Add an activity")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .foregroundStyle(.white)
                        .background(AppColors.coral)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                } else {
                    emptyTripView
                }
            }
            .padding(22)
        }
        .foregroundStyle(AppColors.darkTeal)
        .background(AppColors.cream.ignoresSafeArea())
        .onAppear {
            loadTrip()
        }
        .sheet(isPresented: $showCreateTrip) {
            CreateTripView(
                onBack: {
                    showCreateTrip = false
                },
                onCreate: { newTrip in
                    trip = newTrip
                    saveTrip()
                    showCreateTrip = false
                }
            )
        }
        .alert(
            editingActivity == nil ? "Add activity" : "Edit activity",
            isPresented: $showActivityEditor
        ) {
            TextField("Activity name", text: $activityName)

            Button("Cancel", role: .cancel) {}

            Button("Save") {
                saveActivity()
            }
            .disabled(
                activityName.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .padding(12)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Spacer()

            Text("Périple")
                .font(.system(size: 22, weight: .bold))

            Spacer()

            Image(systemName: "calendar")
                .foregroundStyle(AppColors.teal)
                .padding(12)
                .background(AppColors.mint.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Empty State

    private var emptyTripView: some View {
        VStack(spacing: 18) {

            Image(systemName: "airplane")
                .font(.system(size: 45))
                .foregroundStyle(AppColors.teal)

            Text("Your adventure starts here")
                .font(.title3.bold())

            Text("Create a trip and start planning your favorite places and experiences.")
                .font(.subheadline)
                .foregroundStyle(AppColors.muted)
                .multilineTextAlignment(.center)

            Button {
                showCreateTrip = true
            } label: {
                Text("Create my trip")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(AppColors.coral)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    // MARK: - Trip Card

    private func tripCard(_ trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 14) {

            if trip.destination.lowercased().contains("paris") {
                Image("paris_hero")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            Text(trip.destination)
                .font(.title2.bold())

            HStack {
                Image(systemName: "calendar")

                Text(trip.startDate.formatted(
                    date: .abbreviated, time: .omitted
                ))

                Text("–")

                Text(trip.endDate.formatted(
                    date: .abbreviated, time: .omitted
                ))
            }
            .font(.caption)
            .foregroundStyle(AppColors.muted)

            Text(trip.vibe)
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(AppColors.mint.opacity(0.5))
                .clipShape(Capsule())
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    // MARK: - Activity Card

    private func activityCard(
        _ activity: TripActivity
    ) -> some View {
        HStack(spacing: 14) {

            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 22))
                .foregroundStyle(AppColors.teal)
                .padding(12)
                .background(AppColors.mint.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(activity.name)
                .font(.subheadline.bold())

            Spacer()

            Button {
                editingActivity = activity.id
                activityName = activity.name
                showActivityEditor = true
            } label: {
                Image(systemName: "pencil")
                    .foregroundStyle(AppColors.teal)
            }
            .buttonStyle(.plain)

            Button {
                trip?.activities.removeAll {
                    $0.id == activity.id
                }
                saveTrip()
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(AppColors.coral)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Activity Management

    private func saveActivity() {
        let name = activityName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !name.isEmpty, var currentTrip = trip else {
            return
        }

        if let id = editingActivity {
            if let index = currentTrip.activities.firstIndex(
                where: { $0.id == id }
            ) {
                currentTrip.activities[index].name = name
            }
        } else {
            currentTrip.activities.append(
                TripActivity(name: name)
            )
        }

        trip = currentTrip
        saveTrip()
        editingActivity = nil
        activityName = ""
    }

    // MARK: - Local Storage

    private func saveTrip() {
        guard let trip else { return }

        if let data = try? JSONEncoder().encode(trip) {
            savedTripData = data
        }
    }

    private func loadTrip() {
        trip = try? JSONDecoder().decode(
            Trip.self,
            from: savedTripData
        )
    }
}

#Preview {
    ItineraryView()
}
