import UIKit

class ToDoListTableViewController: UITableViewController, UISearchResultsUpdating {

    var todos: [ToDo] = []
    var filteredTodos: [ToDo] = []

    let searchController = UISearchController(searchResultsController: nil)

    var categories: [ToDoCategory] {
        return ToDoCategory.allCases
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "My To-Dos"
        navigationController?.navigationBar.prefersLargeTitles = true

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(barButtonSystemItem: .add,
                            target: self,
                            action: #selector(addTapped))

        navigationItem.leftBarButtonItem = editButtonItem

        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search tasks"
        definesPresentationContext = true

        // SAMPLE DATA
        todos = [
            // WORK
            ToDo(id: UUID(),
                 title: "Finish project report",
                 isComplete: false,
                 dueDate: Date().addingTimeInterval(3600 * 24),
                 notes: "Finalize and send to manager",
                 category: .work),

            ToDo(id: UUID(),
                 title: "Prepare team meeting slides",
                 isComplete: false,
                 dueDate: Date().addingTimeInterval(3600 * 48),
                 notes: "Include quarterly metrics",
                 category: .work),

            // PERSONAL
            ToDo(id: UUID(),
                 title: "Buy groceries",
                 isComplete: false,
                 dueDate: Date().addingTimeInterval(3600 * 6),
                 notes: "Milk, eggs, fruits",
                 category: .personal),

            ToDo(id: UUID(),
                 title: "Go to the gym",
                 isComplete: false,
                 dueDate: Date().addingTimeInterval(3600 * 12),
                 notes: "Leg day workout",
                 category: .personal),

            // COMPLETED
            ToDo(id: UUID(),
                 title: "Morning meditation",
                 isComplete: true,
                 dueDate: Date().addingTimeInterval(-3600 * 5),
                 notes: "10 minutes mindfulness",
                 category: .completed),

            ToDo(id: UUID(),
                 title: "Clean workspace",
                 isComplete: true,
                 dueDate: Date().addingTimeInterval(-3600 * 24),
                 notes: "Organized desk and files",
                 category: .completed),

            ToDo(id: UUID(),
                 title: "Call family",
                 isComplete: true,
                 dueDate: Date().addingTimeInterval(-3600 * 48),
                 notes: "Weekly catch-up",
                 category: .completed)
        ]

        filteredTodos = todos
    }

    // MARK: - Add

    @objc func addTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let nav = storyboard.instantiateViewController(withIdentifier: "AddToDoNav") as? UINavigationController,
              let addVC = nav.topViewController as? AddToDoViewController
        else { return }

        addVC.onSave = { [weak self] newToDo in
            self?.todos.append(newToDo)
            self?.filteredTodos = self?.todos ?? []
            self?.tableView.reloadData()
        }

        present(nav, animated: true)
    }

    // MARK: - Sections

    override func numberOfSections(in tableView: UITableView) -> Int {
        return categories.count
    }

    override func tableView(_ tableView: UITableView,
                            numberOfRowsInSection section: Int) -> Int {

        let category = categories[section]
        return filteredTodos.filter { $0.category == category }.count
    }

    override func tableView(_ tableView: UITableView,
                            titleForHeaderInSection section: Int) -> String? {
        return categories[section].rawValue.uppercased()
    }

    override func tableView(_ tableView: UITableView,
                            willDisplayHeaderView view: UIView,
                            forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            header.textLabel?.textColor = .secondaryLabel
        }
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "ToDoCell", for: indexPath)

        let category = categories[indexPath.section]
        let items = filteredTodos.filter { $0.category == category }
        let todo = items[indexPath.row]

        cell.textLabel?.attributedText = nil
        cell.textLabel?.text = todo.title
        cell.textLabel?.font = .systemFont(ofSize: 17, weight: .medium)

        cell.detailTextLabel?.text =
            "Due: \(todo.dueDate.formatted(.dateTime.month().day().hour().minute()))"

        cell.detailTextLabel?.textColor = .secondaryLabel

        let now = Date()

        if todo.category == .completed {
            let attributed = NSAttributedString(
                string: todo.title,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: UIColor.systemGray
                ]
            )
            cell.textLabel?.attributedText = attributed
        }
        else if todo.dueDate < now {
            cell.textLabel?.textColor = .systemRed
        }
        else if todo.dueDate < now.addingTimeInterval(24 * 60 * 60) {
            cell.textLabel?.textColor = .systemOrange
        }
        else {
            cell.textLabel?.textColor = .label
        }

        cell.accessoryType = .disclosureIndicator

        return cell
    }

    // MARK: - Delete

    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {

        if editingStyle == .delete {

            let category = categories[indexPath.section]
            let items = filteredTodos.filter { $0.category == category }
            let todoToDelete = items[indexPath.row]

            if let index = todos.firstIndex(where: { $0.id == todoToDelete.id }) {
                todos.remove(at: index)
            }

            filteredTodos = todos
            tableView.reloadData()
        }
    }

    // MARK: - Detail Navigation

    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let category = categories[indexPath.section]
        let items = filteredTodos.filter { $0.category == category }
        let todo = items[indexPath.row]

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(
            withIdentifier: "ToDoDetailViewController"
        ) as? ToDoDetailViewController else { return }

        detailVC.todo = todo
        navigationController?.pushViewController(detailVC, animated: true)
    }

    // MARK: - Search

    func updateSearchResults(for searchController: UISearchController) {

        guard let text = searchController.searchBar.text,
              !text.isEmpty else {
            filteredTodos = todos
            tableView.reloadData()
            return
        }

        filteredTodos = todos.filter {
            $0.title.localizedCaseInsensitiveContains(text) ||
            ($0.notes?.localizedCaseInsensitiveContains(text) ?? false)
        }

        tableView.reloadData()
    }
}
