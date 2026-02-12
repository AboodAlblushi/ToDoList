import UIKit
import UserNotifications

class AddToDoViewController: UITableViewController {

    var onSave: ((ToDo) -> Void)?

    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var isCompleteButton: UIButton!
    @IBOutlet weak var dueDateLabel: UILabel!
    @IBOutlet weak var dueDateDatePicker: UIDatePicker!
    @IBOutlet weak var notesTextView: UITextView!

    var isDatePickerHidden = true
    var selectedCategory: ToDoCategory = .work

    let dateLabelIndexPath = IndexPath(row: 0, section: 1)
    let datePickerIndexPath = IndexPath(row: 1, section: 1)
    let notesIndexPath = IndexPath(row: 0, section: 2)

    let categorySection = 3

    override func viewDidLoad() {
        super.viewDidLoad()

        dueDateDatePicker.date = Date().addingTimeInterval(24 * 60 * 60)
        updateDueDateLabel(date: dueDateDatePicker.date)

        isCompleteButton.setImage(UIImage(systemName: "bell"), for: .normal)
        isCompleteButton.setImage(UIImage(systemName: "bell.fill"), for: .selected)

        title = "New To-Do"

        navigationItem.leftBarButtonItem =
            UIBarButtonItem(barButtonSystemItem: .cancel,
                            target: self,
                            action: #selector(cancelTapped))

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(barButtonSystemItem: .save,
                            target: self,
                            action: #selector(saveTapped))

        updateCategoryCheckmarks()
    }

    func updateDueDateLabel(date: Date) {
        dueDateLabel.text =
            date.formatted(
                .dateTime
                    .month(.defaultDigits)
                    .day()
                    .year(.twoDigits)
                    .hour()
                    .minute()
            )
    }

    // MARK: - Notification Scheduler

    func scheduleNotification(for todo: ToDo) {

        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = todo.title
        content.sound = .default

        let triggerDate = todo.dueDate
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: triggerDate.timeIntervalSinceNow,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: todo.id.uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    @objc func cancelTapped() {
        dismiss(animated: true)
    }

    @objc func saveTapped() {
        guard let text = titleTextField.text, !text.isEmpty else { return }

        let newToDo = ToDo(
            id: UUID(),
            title: text,
            isComplete: false,
            dueDate: dueDateDatePicker.date,
            notes: notesTextView.text.isEmpty ? nil : notesTextView.text,
            category: selectedCategory
        )

        // 🔔 If reminder button selected → schedule notification
        if isCompleteButton.isSelected,
           dueDateDatePicker.date > Date() {

            scheduleNotification(for: newToDo)
        }

        onSave?(newToDo)
        dismiss(animated: true)
    }

    @IBAction func isCompleteButtonTapped(_ sender: UIButton) {
        sender.isSelected.toggle()
    }

    @IBAction func datePickerChanged(_ sender: UIDatePicker) {
        updateDueDateLabel(date: sender.date)
    }

    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {

        switch indexPath {

        case datePickerIndexPath where isDatePickerHidden:
            return 0

        case notesIndexPath:
            return 200

        default:
            return UITableView.automaticDimension
        }
    }

    override func tableView(_ tableView: UITableView,
                            estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {

        switch indexPath {

        case datePickerIndexPath:
            return 216

        case notesIndexPath:
            return 200

        default:
            return UITableView.automaticDimension
        }
    }

    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        if indexPath == dateLabelIndexPath {
            isDatePickerHidden.toggle()
            tableView.beginUpdates()
            tableView.endUpdates()
            return
        }

        if indexPath.section == categorySection {
            selectedCategory = ToDoCategory.allCases[indexPath.row]
            updateCategoryCheckmarks()
        }
    }

    func updateCategoryCheckmarks() {
        for (index, category) in ToDoCategory.allCases.enumerated() {
            let indexPath = IndexPath(row: index, section: categorySection)
            let cell = tableView.cellForRow(at: indexPath)
            cell?.accessoryType = (category == selectedCategory) ? .checkmark : .none
        }
    }
}
