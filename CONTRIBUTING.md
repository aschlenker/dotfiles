# Contributing

## Format

```bash
shfmt -l -w includes/*
shfmt -l -w bootstrap
shfmt -l -w config/zsh/.solanum
shfmt -l -w config/zsh/.zshrc
shfmt -l -w config/bash/*
npx prettier --write .
```

## Check

```bash
shellcheck -x -s bash -o all includes/*
shellcheck -x -s bash -o all bootstrap
shellcheck -x -s bash -o all config/zsh/.*
shellcheck -x -s bash -o all config/bash/*
```
