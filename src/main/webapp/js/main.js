/**
 * Client-side helpers for the feedback form and admin table.
 */

document.addEventListener('DOMContentLoaded', function () {
    const feedbackTextarea = document.getElementById('feedbackText');
    const charCounter = document.getElementById('charCount');

    function updateCharCount() {
        if (!feedbackTextarea || !charCounter) return;
        const len = feedbackTextarea.value.length;
        charCounter.textContent = len;
        charCounter.style.color = len < 10 ? '#dc2626' : '#16a34a';
    }

    if (feedbackTextarea && charCounter) {
        updateCharCount();
        feedbackTextarea.addEventListener('input', updateCharCount);
        const form = feedbackTextarea.closest('form');
        if (form) {
            form.addEventListener('reset', function () {
                setTimeout(updateCharCount, 0);
            });
        }
    }

    const searchInput = document.getElementById('tableSearch');
    const dataTable = document.getElementById('feedbackTable');

    if (searchInput && dataTable) {
        searchInput.addEventListener('keyup', function () {
            const query = this.value.toLowerCase().trim();
            const rows = dataTable.querySelectorAll('tbody tr');

            rows.forEach(function (row) {
                const text = row.textContent.toLowerCase();
                row.style.display = text.indexOf(query) !== -1 ? '' : 'none';
            });
        });
    }
});

/**
 * Export visible rows of the feedback table as a CSV file.
 */
function exportTableToCSV(filename) {
    const table = document.getElementById('feedbackTable');
    if (!table) return;

    const csv = [];
    const rows = table.querySelectorAll('tr');

    for (let i = 0; i < rows.length; i++) {
        if (rows[i].style.display === 'none') continue;
        const cols = rows[i].querySelectorAll('td, th');
        if (cols.length === 1) continue; // skip empty-state row
        const colLimit = cols.length > 1 ? cols.length - 1 : cols.length;
        const row = [];

        for (let j = 0; j < colLimit; j++) {
            let data = cols[j].innerText.replace(/(\r\n|\n|\r)/gm, ' ').replace(/\s\s+/g, ' ').trim();
            data = data.replace(/"/g, '""');
            row.push('"' + data + '"');
        }
        csv.push(row.join(','));
    }

    const blob = new Blob(['\uFEFF' + csv.join('\n')], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    link.download = filename || 'student_feedback_report.csv';
    link.href = URL.createObjectURL(blob);
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(link.href);
}
