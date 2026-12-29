import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            MembersView()
                .tabItem { Label("成员", systemImage: "person.3.fill") }
            TaskBoardView()
                .tabItem { Label("任务板", systemImage: "list.clipboard.fill") }
        }
    }
}

// MARK: - 成员列表（两列卡片）

struct MembersView: View {
    @EnvironmentObject var store: TaskStore
    @State private var dispatchTo: Member?

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(Member.all) { member in
                        MemberCard(member: member,
                                   total: store.count(for: member),
                                   done: store.doneCount(for: member))
                            .onTapGesture { dispatchTo = member }
                    }
                }
                .padding(16)
            }
            .background(Color(red: 1.0, green: 0.98, blue: 0.93))
            .navigationTitle("龙珠主角团办公室")
            .sheet(item: $dispatchTo) { member in
                DispatchView(member: member)
            }
        }
    }
}

struct MemberCard: View {
    let member: Member
    let total: Int
    let done: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Circle().fill(total > done ? Color.orange : Color.green)
                    .frame(width: 9, height: 9)
                Text(total > done ? "忙碌中" : "待命")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            Text(member.slogan)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(member.color, in: Capsule())
            Text(member.emoji).font(.system(size: 54))
            Text(member.name).font(.title3.bold())
            Text(member.role).font(.subheadline).foregroundStyle(.secondary)
            Divider()
            Text("任务 \(total) · 已交 \(done)")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
    }
}

// MARK: - 派活

struct DispatchView: View {
    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) var dismiss
    let member: Member
    @State private var title = ""
    @State private var detail = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("派给") {
                    HStack {
                        Text(member.emoji).font(.title2)
                        VStack(alignment: .leading) {
                            Text(member.name).font(.headline)
                            Text(member.role).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                Section("任务") {
                    TextField("任务标题", text: $title)
                    TextField("补充说明（可空）", text: $detail, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("派活")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("派出去") {
                        store.add(member: member, title: title, detail: detail)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - 任务板

struct TaskBoardView: View {
    @EnvironmentObject var store: TaskStore
    @State private var filter: TaskStatus?

    private var shown: [OfficeTask] {
        guard let filter else { return store.tasks }
        return store.tasks.filter { $0.status == filter }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("状态", selection: $filter) {
                    Text("全部").tag(TaskStatus?.none)
                    ForEach(TaskStatus.allCases) { s in
                        Text(s.rawValue).tag(TaskStatus?.some(s))
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if shown.isEmpty {
                    ContentUnavailableView("还没有任务",
                                           systemImage: "tray",
                                           description: Text("去成员页点一位成员派活"))
                } else {
                    List {
                        ForEach(shown) { task in
                            TaskRow(task: task)
                        }
                        .onDelete { offsets in
                            offsets.map { shown[$0] }.forEach(store.delete)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("任务板")
        }
    }
}

struct TaskRow: View {
    @EnvironmentObject var store: TaskStore
    let task: OfficeTask

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(task.member.emoji)
                Text(task.title).font(.headline)
                Spacer()
                Menu {
                    ForEach(TaskStatus.allCases) { s in
                        Button(s.rawValue) { store.setStatus(task, s) }
                    }
                } label: {
                    Text(task.status.rawValue)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9).padding(.vertical, 4)
                        .background(task.status.color, in: Capsule())
                }
            }
            if !task.detail.isEmpty {
                Text(task.detail).font(.subheadline).foregroundStyle(.secondary)
            }
            Text("\(task.member.name) · \(task.createdAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}
