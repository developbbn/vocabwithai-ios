//
//  WordHeroCard.swift
//  VocabApp
//
//  Created on 2026-04-20
//
//  WordDetailView 상단 단어 카드.
//  WORD 배지 + 큰 한자 + 히라가나(블루) + 한국어 뜻.
//  하단: 등록 날짜 + "오늘로 변경" 버튼 (onRefreshDate가 있을 때만).
//

import SwiftUI

struct WordHeroCard: View {

    let word: Word

    /// "오늘로 변경" 탭 시 호출. nil이면 하단 등록 날짜 영역을 숨김.
    var onRefreshDate: (() -> Void)? = nil

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()

    var body: some View {
        VStack(spacing: 0) {

            // 상단: WORD 배지 (좌측 정렬)
            HStack {
                wordBadge
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)

            // 메인 콘텐츠
            VStack(spacing: 12) {

                // 단어 (큰 한자)
                Text(word.word)
                    .font(.system(size: 56, weight: .heavy))
                    .foregroundColor(.themeTextPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                // 히라가나 — 블루
                if !word.pronunciation.isEmpty {
                    Text(word.pronunciation)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.themeBlue)
                }

                // 뜻
                Text(word.meaning)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.themeTextPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, onRefreshDate == nil ? 32 : 24)

            // 하단: 등록 날짜 + 오늘로 변경
            if let onRefreshDate {
                Rectangle()
                    .fill(Color.themeBorder)
                    .frame(height: 1)
                    .padding(.horizontal, 24)

                registeredDateRow(onRefreshDate: onRefreshDate)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 18)
            }
        }
        .background(Color.themeCardBackground)
        .cornerRadius(ThemeRadius.large)
        .themeCardShadow()
    }

    // MARK: - Registered Date

    private func registeredDateRow(onRefreshDate: @escaping () -> Void) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(Self.dateFormatter.string(from: word.createdAt)) 등록")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.themeTextPrimary)
                Text("바꾸면 서재 맨 위로 올라와요")
                    .font(.system(size: 12))
                    .foregroundColor(.themeTextSecondary)
            }

            Spacer()

            Button(action: onRefreshDate) {
                Text("오늘로 변경")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.themeBlue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(Color.themeBlueSoft2)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - WORD Badge

    /// PDF의 "🀄 WORD" 블루 알약 배지.
    private var wordBadge: some View {
        HStack(spacing: 6) {
            Text("🀄")
                .font(.system(size: 11))
            Text("WORD")
                .font(.system(size: 11, weight: .bold))
                .tracking(0.5)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(Color.themeBlue)
        )
    }
}

// MARK: - Preview

struct WordHeroCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            WordHeroCard(word: Word(
                word: "勇気",
                meaning: "용기",
                pronunciation: "ゆうき",
                memo: ""
            ), onRefreshDate: {})
            .padding()

            WordHeroCard(word: Word(
                word: "図書館",
                meaning: "도서관",
                pronunciation: "としょかん",
                memo: ""
            ))
            .padding()
        }
        .background(Color.themeBackground)
    }
}
