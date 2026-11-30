# Git

## Mail Overwrite

```bash
brew install git-filter-repo

# check
git log --all --format='%h %ad %an <%ae> %cn <%ce>'

# clean
git filter-repo --force --commit-callback '
  if commit.author_email == b"remove@this.mail":
      commit.author_email = b"with@this.mail"
  if commit.committer_email == b"remove@this.mail":
      commit.committer_email = b"with@this.mail"
'

# re-add remotes
git remote -v
git remote add origin https://some.example/repository.git

# confirm
git log --all --format='%h %ad %an <%ae> %cn <%ce>'

# send it
git fetch
git push --force origin main
```
