# Pushing our parts to the NAAP repo

Each person pushes their own files, one commit per file, on their own branch. Then a pull request goes into main.

Order: Sprint 1 Sabin, Rujab, Unish. Then Sprint 2 Sabin, Rujab, Unish.
Each person waits until the one before them is merged. The script checks this and stops if it's too early.

- `plan.txt` lists every file, who commits it and the commit message.
- `sprint-1/` holds the Sprint 1 versions. Sprint 2 uses the files in the project itself.

Windows:

    powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\NAAP_Blueprint\sprints\push-part.ps1" Sabin 1

Mac (inside your naap-blueprint folder):

    bash sprints/push-part.sh Rujab 1

Change the name and the sprint number. After it pushes, open a pull request from your branch into main and merge it with "Create a merge commit".
