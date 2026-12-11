//
//  MultipleChoiceTypeView.swift
//  VocabWithAI
//
//  Created on 2026-03-07
//

import SwiftUI

// MARK: - 객관식 퀴즈 타입
enum MultipleChoiceType {
    case kanji      // 한자 퀴즈
    case pronunciation // 발음 퀴즈
}

// MARK: - MultipleChoiceTypeView
struct MultipleChoiceTypeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var repository = WordRepository.shared

    /// 퀴즈에 포함할 단어의 등록 날짜 필터
    @State private var dateFilter: QuizDateFilter = .all
    @State private var showRangeSheet = false
    /// "직접 선택" 시트의 초기값 (마지막으로 적용한 범위 유지)
    @State private var customStart: Date = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()
    @State private var customEnd: Date = Date()

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // 뒤로가기
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.black)
                }
                .padding(.top, 20)
                .padding(.horizontal, 24)

                // 타이틀
                Text("어떤 방식으로\n풀까요?")
                    .font(.system(size: 32, weight: .bold))
                    .lineSpacing(4)
                    .padding(.horizontal, 24)
                    .padding(.top, 32)
                    .padding(.bottom, 24)

                // 등록 날짜 필터
                dateFilterSection
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)

                // 퀴즈 타입 카드들
                VStack(spacing: 16) {
                    MultipleChoiceTypeCard(
                        iconName: "textformat",
                        iconColor: .blue,
                        iconBg: Color(red: 0.88, green: 0.92, blue: 0.98),
                        title: "한자 퀴즈",
                        description: "한자를 보고 알맞은 뜻과\n음독/훈독을 선택합니다.",
                        destination: AnyView(MultipleChoiceQuizView(mode: .kanji, dateFilter: dateFilter))
                    )

                    MultipleChoiceTypeCard(
                        iconName: "speaker.wave.2.fill",
                        iconColor: .blue,
                        iconBg: Color(red: 0.88, green: 0.92, blue: 0.98),
                        title: "발음 퀴즈",
                        description: "히라가나 발음을 듣거나\n보고 정확한 소리를 맞힙니다.",
                        destination: AnyView(MultipleChoiceQuizView(mode: .pronunciation, dateFilter: dateFilter))
                    )
                }
                .padding(.horizontal, 16)

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showRangeSheet) {
            QuizDateRangeSheet(
                initialStart: customStart,
                initialEnd: customEnd,
                words: repository.words
            ) { start, end in
                customStart = start
                customEnd = end
                dateFilter = .custom(start: start, end: end)
                showRangeSheet = false
            }
        }
    }

    // MARK: - 등록 날짜 필터

    private var isCustomFilter: Bool {
        if case .custom = dateFilter { return true }
        return false
    }

    /// 필터에 걸리는 퀴즈 가능 단어 수
    private var filteredCount: Int {
        dateFilter.quizWords(from: repository.words).count
    }

    /// 우측 상단 요약: "128개 단어" / 직접 선택이면 "11.18 ~ 12.11 · 41개 단어"
    private var summaryText: String {
        if case .custom(let start, let end) = dateFilter {
            let f = DateFormatter()
            f.dateFormat = "MM.dd"
            return "\(f.string(from: start)) ~ \(f.string(from: end)) · \(filteredCount)개 단어"
        }
        return "\(filteredCount)개 단어"
    }

    private var dateFilterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("등록 날짜")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                Spacer()
                Text(summaryText)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.themeBlue)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip("전체", isSelected: !showRangeSheet && dateFilter == .all) {
                        dateFilter = .all
                    }
                    filterChip("오늘", isSelected: !showRangeSheet && dateFilter == .today) {
                        dateFilter = .today
                    }
                    filterChip("최근 7일", isSelected: !showRangeSheet && dateFilter == .last7Days) {
                        dateFilter = .last7Days
                    }
                    filterChip("직접 선택", isSelected: showRangeSheet || isCustomFilter) {
                        showRangeSheet = true
                    }
                }
            }
        }
    }

    private func filterChip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    Capsule().fill(isSelected ? Color.themeBlue : Color(red: 0.91, green: 0.91, blue: 0.93))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - QuizDateRangeSheet
/// "직접 선택" 시 뜨는 등록 날짜 범위 시트.
/// 시작일/종료일 줄을 탭하면 아래에 달력이 펼쳐진다.
struct QuizDateRangeSheet: View {
    let words: [Word]
    let onApply: (Date, Date) -> Void

    private enum Field { case start, end }

    @State private var start: Date
    @State private var end: Date
    @State private var editing: Field? = nil

    init(initialStart: Date, initialEnd: Date, words: [Word], onApply: @escaping (Date, Date) -> Void) {
        let today = Date()
        let clampedEnd = min(initialEnd, today)
        _start = State(initialValue: min(initialStart, clampedEnd))
        _end = State(initialValue: clampedEnd)
        self.words = words
        self.onApply = onApply
    }

    private var count: Int {
        QuizDateFilter.custom(start: start, end: end).quizWords(from: words).count
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yyyy.MM.dd"
        return f
    }()

    private func label(for date: Date) -> String {
        let text = Self.dateFormatter.string(from: date)
        return Calendar.current.isDateInToday(date) ? "\(text) (오늘)" : text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 타이틀
            VStack(alignment: .leading, spacing: 6) {
                Text("등록 날짜 범위")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Text("이 기간에 등록한 단어만 퀴즈로 풀어요.")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.top, 28)
            .padding(.bottom, 16)

            // 시작일 / 종료일
            VStack(spacing: 0) {
                dateRow("시작일", date: start, field: .start)
                if editing == .start {
                    DatePicker("", selection: $start, in: ...end, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .environment(\.locale, Locale(identifier: "ko_KR"))
                        .padding(.horizontal, 8)
                }

                Rectangle()
                    .fill(Color.black.opacity(0.06))
                    .frame(height: 1)

                dateRow("종료일", date: end, field: .end)
                if editing == .end {
                    DatePicker("", selection: $end, in: start...Date(), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .environment(\.locale, Locale(identifier: "ko_KR"))
                        .padding(.horizontal, 8)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(red: 0.97, green: 0.97, blue: 0.98))
            )

            Spacer(minLength: 16)

            // 적용 버튼
            Button {
                onApply(start, end)
            } label: {
                Text(count > 0 ? "\(count)개 단어로 적용" : "이 기간에 등록한 단어가 없어요")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(count > 0 ? Color.themeBlue : Color.gray.opacity(0.4))
                    )
            }
            .buttonStyle(.plain)
            .disabled(count == 0)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
        .presentationDetents([.height(editing == nil ? 340 : 700)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
    }

    private func dateRow(_ title: String, date: Date, field: Field) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                editing = (editing == field) ? nil : field
            }
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(.black)
                Spacer()
                Text(label(for: date))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(editing == field ? .themeBlue : .black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.91, green: 0.91, blue: 0.93))
                    )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - MultipleChoiceTypeCard
struct MultipleChoiceTypeCard: View {
    let iconName: String
    let iconColor: Color
    let iconBg: Color
    let title: String
    let description: String
    let destination: AnyView

    @State private var navigating = false

    var body: some View {
        Button(action: { navigating = true }) {
            VStack(alignment: .leading, spacing: 16) {
                // 아이콘
                RoundedRectangle(cornerRadius: 16)
                    .fill(iconBg)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: iconName)
                            .font(.system(size: 26))
                            .foregroundColor(iconColor)
                    )

                // 텍스트
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)

                    Text(description)
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }

                // 시작하기
                HStack(spacing: 4) {
                    Text("시작하기")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.blue)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 2)
        }
        .navigationDestination(isPresented: $navigating) {
            destination
        }
    }
}

// MARK: - Preview
struct MultipleChoiceTypeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MultipleChoiceTypeView()
        }
    }
}
