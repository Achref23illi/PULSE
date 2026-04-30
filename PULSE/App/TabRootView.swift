//
//  TabRootView.swift
//  PULSE
//
//  iOS 26 native floating Liquid Glass TabView. Each tab owns its own
//  NavigationStack so deep links and per-tab routes work independently.
//

import SwiftUI

enum AppTab: Hashable {
    case today, coach, insights, library, profile, search
}

/// Routes pushed onto a tab's NavigationStack.
enum AppRoute: Hashable {
    case exerciseDetail(Exercise)
    case workoutCompletion(WorkoutCompletion)
    case schedule
    case goals
    case achievements
    case friends
    case friendProfile(Friend)
    case challenges
    case notifications
    case search
    case paywall
    case settings
    case programs
    case workoutBuilder
    case warmup
    case sleep
    case heartRate
    case nutrition
    case hydration
    case weight
    case progressPhotos
    case messages
    case weeklyReview
    case streak
    case prDetail(PersonalRecord)
    case referral
}

struct TabRootView: View {

    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    @State private var tab: AppTab = .today
    @State private var todayPath = NavigationPath()
    @State private var coachPath = NavigationPath()
    @State private var insightsPath = NavigationPath()
    @State private var libraryPath = NavigationPath()
    @State private var profilePath = NavigationPath()

    @State private var presentingWorkout: Workout? = nil
    @State private var presentingCoach: Bool = false
    @State private var presentingForm: Bool = false
    @State private var presentingPaywall: Bool = false
    @State private var presentingWellness: Bool = false

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "house.fill", value: AppTab.today) {
                NavigationStack(path: $todayPath) {
                    HomeView(
                        onStartWorkout: { presentingWorkout = $0 },
                        onTapCoach: { presentingCoach = true },
                        onSelectExercise: { todayPath.append(AppRoute.exerciseDetail($0)) },
                        onOpenActivity: { tab = .insights },
                        onOpenSchedule: { todayPath.append(AppRoute.schedule) }
                    )
                    .navigationDestination(for: AppRoute.self) { destination(for: $0) }
                    .navigationDestination(for: Exercise.self) {
                        ExerciseDetailView(exercise: $0)
                    }
                }
            }

            Tab("Coach", systemImage: "circle.dotted", value: AppTab.coach) {
                NavigationStack(path: $coachPath) {
                    InsightsFeedView()
                        .navigationDestination(for: AppRoute.self) { destination(for: $0) }
                }
            }

            Tab("Insights", systemImage: "chart.line.uptrend.xyaxis", value: AppTab.insights) {
                NavigationStack(path: $insightsPath) {
                    ActivityDashboardView()
                        .navigationDestination(for: AppRoute.self) { destination(for: $0) }
                }
            }

            Tab("Library", systemImage: "square.grid.2x2.fill", value: AppTab.library) {
                NavigationStack(path: $libraryPath) {
                    LibraryView()
                        .navigationDestination(for: Exercise.self) {
                            ExerciseDetailView(exercise: $0)
                        }
                        .navigationDestination(for: AppRoute.self) { destination(for: $0) }
                }
            }

            Tab("You", systemImage: "person.fill", value: AppTab.profile) {
                NavigationStack(path: $profilePath) {
                    ProfileView(
                        onAchievements: { profilePath.append(AppRoute.achievements) },
                        onFriends: { profilePath.append(AppRoute.friends) },
                        onNotifications: { profilePath.append(AppRoute.notifications) },
                        onPaywall: { presentingPaywall = true }
                    )
                    .navigationDestination(for: AppRoute.self) { destination(for: $0) }
                }
            }

            Tab(value: AppTab.search, role: .search) {
                NavigationStack {
                    SearchView()
                        .navigationDestination(for: Exercise.self) {
                            ExerciseDetailView(exercise: $0)
                        }
                }
            }
        }
        .tint(accent.color)
        .tabBarMinimizeBehavior(.onScrollDown)
        .fullScreenCover(item: $presentingWorkout) { w in
            LiveWorkoutView(
                workout: w,
                onClose: { presentingWorkout = nil },
                onOpenForm: { presentingForm = true },
                onComplete: { completion in
                    presentingWorkout = nil
                    todayPath.append(AppRoute.workoutCompletion(completion))
                }
            )
            .fullScreenCover(isPresented: $presentingForm) {
                FormAnalysisView(onClose: { presentingForm = false })
            }
        }
        .sheet(isPresented: $presentingCoach) {
            ChatView(onClose: { presentingCoach = false })
        }
        .sheet(isPresented: $presentingPaywall) {
            NavigationStack { PaywallView() }
        }
        .sheet(isPresented: $presentingWellness) {
            WellnessCheckInView()
        }
        .onChange(of: tab) {
            Haptics.play(.selection)
        }
        .onOpenURL { url in
            switch url.host {
            case "coach":
                presentingCoach = true
            case "workout":
                presentingWorkout = MockData.todaysWorkout
            case "search":
                tab = .search
            default:
                break
            }
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .exerciseDetail(let ex):
            ExerciseDetailView(exercise: ex)
        case .workoutCompletion(let c):
            WorkoutCompletionView(completion: c, onDone: {
                todayPath = NavigationPath()
            })
        case .schedule:        ScheduleView()
        case .goals:           GoalsView()
        case .achievements:    AchievementsView()
        case .friends:         FriendsView()
        case .notifications:   NotificationsView()
        case .search:          SearchView()
        case .paywall:         PaywallView()
        case .settings:        SettingsView()
        case .programs:        ProgramsView()
        case .workoutBuilder:  WorkoutBuilderView()
        case .warmup:          WarmupBuilderView()
        case .sleep:           SleepDetailView()
        case .heartRate:       HeartRateDetailView()
        case .nutrition:       NutritionLogView()
        case .hydration:       HydrationView()
        case .weight:          WeightTrackerView()
        case .progressPhotos:  ProgressPhotosView()
        case .messages:        MessagesListView()
        case .weeklyReview:    WeeklyReviewView()
        case .streak:          StreakDetailView()
        case .prDetail(let p): PRDetailView(pr: p)
        case .referral:        ReferralView()
        case .friendProfile(let f): FriendProfileView(friend: f)
        case .challenges:      ChallengesView()
        }
    }
}

#Preview {
    TabRootView()
        .environment(User())
        .preferredColorScheme(.dark)
}
