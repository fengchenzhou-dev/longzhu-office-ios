import Foundation
import SwiftUI

struct Member: Identifiable, Hashable {
    let id: String
    let name: String
    let role: String
    let slogan: String
    let emoji: String
    let color: Color

    static let all: [Member] = [
        Member(id: "yangjian", name: "杨间", role: "队长 · 派活", slogan: "任务我来派，进度我来盯", emoji: "👁️", color: .red),
        Member(id: "lumingfei", name: "路明非", role: "签到专员", slogan: "每天签到，一个不落", emoji: "⚔️", color: .orange),
        Member(id: "piccolo", name: "比克", role: "果园园丁", slogan: "浇水打卡，苹果管够", emoji: "🍎", color: .green),
        Member(id: "fangyuan", name: "方源", role: "羊毛猎手", slogan: "只找 0.01 和 0.1 的", emoji: "🪶", color: .teal),
        Member(id: "wangshanshan", name: "王姗姗", role: "编剧", slogan: "脚本口语化，带梗不带料", emoji: "✍️", color: .pink),
        Member(id: "bulma", name: "布尔玛", role: "快递专员", slogan: "包裹到哪，我盯到哪", emoji: "📦", color: .blue),
        Member(id: "yezhen", name: "叶真", role: "喝水提醒专员", slogan: "每天 1500ml，一杯不少", emoji: "💧", color: .cyan),
    ]
}

enum TaskStatus: String, Codable, CaseIterable, Identifiable {
    case queued = "待办"
    case doing = "进行中"
    case done = "已交活"
    case blocked = "受阻"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .queued: return .gray
        case .doing: return .orange
        case .done: return .green
        case .blocked: return .red
        }
    }
}

struct OfficeTask: Identifiable, Codable {
    var id = UUID()
    var memberID: String
    var title: String
    var detail: String
    var status: TaskStatus = .queued
    var createdAt = Date()

    var member: Member {
        Member.all.first { $0.id == memberID } ?? Member.all[0]
    }
}

final class TaskStore: ObservableObject {
    @Published var tasks: [OfficeTask] = [] {
        didSet { save() }
    }

    private let key = "longzhu.office.tasks.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([OfficeTask].self, from: data) {
            tasks = decoded
        }
    }

    func add(member: Member, title: String, detail: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        tasks.insert(OfficeTask(memberID: member.id, title: trimmed, detail: detail), at: 0)
    }

    func setStatus(_ task: OfficeTask, _ status: TaskStatus) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx].status = status
    }

    func delete(_ task: OfficeTask) {
        tasks.removeAll { $0.id == task.id }
    }

    func count(for member: Member) -> Int {
        tasks.filter { $0.memberID == member.id }.count
    }

    func doneCount(for member: Member) -> Int {
        tasks.filter { $0.memberID == member.id && $0.status == .done }.count
    }

    private func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
