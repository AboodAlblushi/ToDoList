import UIKit

class ToDoDetailViewController: UIViewController {

    var todo: ToDo?

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var dueDateLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var notesTextView: UITextView!

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let todo = todo else { return }

        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = .systemGroupedBackground

        // Add Share button
        navigationItem.rightBarButtonItem =
            UIBarButtonItem(barButtonSystemItem: .action,
                            target: self,
                            action: #selector(shareTapped))

        titleLabel.text = todo.title
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)

        dueDateLabel.text =
            "Due: " + todo.dueDate.formatted(.dateTime.month().day().year().hour().minute())
        dueDateLabel.textColor = .secondaryLabel

        categoryLabel.text = "Category: \(todo.category.rawValue)"
        categoryLabel.textColor = .systemBlue

        notesTextView.text = todo.notes ?? "No notes added"
        notesTextView.isEditable = false
        notesTextView.layer.cornerRadius = 12
        notesTextView.backgroundColor = .secondarySystemBackground
    }

    @objc func shareTapped() {

        guard let todo = todo else { return }

        let textToShare = """
        📝 \(todo.title)

        Category: \(todo.category.rawValue)
        Due: \(todo.dueDate.formatted())

        Notes:
        \(todo.notes ?? "None")
        """

        let activityVC = UIActivityViewController(
            activityItems: [textToShare],
            applicationActivities: nil
        )

        present(activityVC, animated: true)
    }
}
