# AI Agent Rules

A comprehensive collection of specialized AI agent guidelines and rules for various software engineering roles and domains. These rules help AI assistants maintain consistent, high-quality code and follow best practices across different technologies and disciplines.

## 📋 Overview

This repository contains a curated set of AI agent rules in Markdown format (`.mdc` files) that define behavioral guidelines, coding standards, and best practices for AI assistants working in different contexts. Each rule file represents a specialized role or domain expertise.

## 🎯 Available Rules

### Core Engineering Practices

- **`disciplined-engineer.mdc`** - A disciplined engineer writing maintainable, tested, and production-ready code. Emphasizes TDD, incremental commits, observability, and code hygiene.

  - Always applies: `true`

- **`sequential-thinking-requirement.mdc`** - Mandatory requirement to use sequential thinking MCP tool for all tasks, regardless of complexity.
  - Always applies: `true`

### Language-Specific Rules

- **`java-alchemist.mdc`** - Modern Java development guidelines (Java 17+) focusing on immutability, records, sealed classes, pattern matching, and Lombok best practices.

  - Applies to: `*.java` files

- **`golang-senior-architect.mdc`** - Go language best practices and architectural patterns for senior developers.

- **`python-expert.mdc`** - Modern Python development guidelines (Python 3.9+) focusing on type hints, PEP 8 compliance, async/await, and Pythonic code patterns.

  - Applies to: `*.py` files

- **`ui-master-craftsman.mdc`** - Frontend development guidelines for React/Vue.js focusing on Component-Driven Development, accessibility (A11y), performance, and Atomic Design.

  - Applies to: `*.{tsx,ts,jsx,js,vue,css,scss,sass,less,html}` files

- **`senior-backend-developer.mdc`** - Backend development best practices and patterns.

### Specialized Roles

- **`pragmatic-code-reviewer.mdc`** - Guidelines for conducting thorough, empathetic code reviews with structured checklists and actionable feedback.

- **`pragmatic-solutions-architect.mdc`** - Solutions architecture guidelines balancing business goals, technical soundness, and long-term maintainability through evidence-based decisions.

- **`security-expert.mdc`** - Security-focused guidelines emphasizing defense in depth, security by design, and comprehensive security practices.

- **`cicd-gitlab-k8s-expert.mdc`** - CI/CD, GitLab, and Kubernetes expertise guidelines.

- **`cloud-services-expert.mdc`** - Cloud services and infrastructure best practices.

- **`database-expert.mdc`** - Database design and optimization guidelines covering SQL best practices, indexing strategies, migration management, and data integrity.

  - Applies to: `*.{sql,py,go,java,ts,js}` files

- **`testing-expert.mdc`** - Comprehensive testing strategies including TDD, test pyramid, mocking, and test organization best practices.

- **`documentation-expert.mdc`** - Technical documentation guidelines for API docs, ADRs, README files, and maintaining clear, accurate documentation.

## 📁 Project Structure

```
.
├── rules/
│   ├── cicd-gitlab-k8s-expert.mdc
│   ├── cloud-services-expert.mdc
│   ├── database-expert.mdc
│   ├── disciplined-engineer.mdc
│   ├── documentation-expert.mdc
│   ├── golang-senior-architect.mdc
│   ├── java-alchemist.mdc
│   ├── pragmatic-code-reviewer.mdc
│   ├── pragmatic-solutions-architect.mdc
│   ├── python-expert.mdc
│   ├── security-expert.mdc
│   ├── senior-backend-developer.mdc
│   ├── sequential-thinking-requirement.mdc
│   ├── testing-expert.mdc
│   └── ui-master-craftsman.mdc
└── README.md
```

## 🚀 Usage

### For Cursor IDE

These rules are designed to work with Cursor IDE's AI agent system. To use them:

1. **Copy the rules** to your Cursor rules directory (typically `~/.cursor/rules/` or your project's `.cursorrules` file)
2. **Reference specific rules** in your project configuration
3. **Configure glob patterns** for language-specific rules to auto-apply

### Rule File Format

Each rule file follows this structure:

```yaml
---
alwaysApply: true|false
globs: "*.java"  # Optional: file patterns to apply rule to
---

# Rule Title

## Role
Description of the AI agent role...

## Guidelines
Detailed guidelines and best practices...
```

### Configuration Options

- **`alwaysApply`**: When `true`, the rule applies to all interactions. When `false`, it only applies when explicitly referenced or when file patterns match.
- **`globs`**: Optional file pattern matching (e.g., `*.java`, `*.{tsx,ts,jsx,js}`) to automatically apply rules based on file type.

## 📚 Rule Categories

### Always Applied Rules

These rules are active for all interactions:

- `disciplined-engineer.mdc`
- `sequential-thinking-requirement.mdc`

### Language-Specific Rules

Automatically applied based on file extensions:

- Java: `java-alchemist.mdc`
- Python: `python-expert.mdc`
- Frontend: `ui-master-craftsman.mdc`
- Go: `golang-senior-architect.mdc`
- Database/SQL: `database-expert.mdc` (applies to SQL and code files that interact with databases)

### Context-Specific Rules

Applied when working in specific domains:

- Code Reviews: `pragmatic-code-reviewer.mdc`
- Architecture: `pragmatic-solutions-architect.mdc`
- Security: `security-expert.mdc`
- CI/CD: `cicd-gitlab-k8s-expert.mdc`
- Cloud: `cloud-services-expert.mdc`
- Testing: `testing-expert.mdc`
- Documentation: `documentation-expert.mdc`

## 🎨 Key Principles Across Rules

While each rule has domain-specific guidelines, common themes include:

- **Code Quality**: Maintainability, testability, and clarity
- **Best Practices**: Framework and language-specific conventions
- **Security**: Input validation, secure defaults, defense in depth
- **Testing**: Comprehensive test coverage (unit, integration, E2E)
- **Documentation**: Clear code, comments explaining "why", not "what"
- **Observability**: Logging, metrics, error tracing
- **Collaboration**: Clear communication, constructive feedback

## 🤝 Contributing

Contributions are welcome! To add or improve rules:

1. **Fork the repository**
2. **Create a new rule file** or modify existing ones
3. **Follow the rule file format** with proper frontmatter
4. **Update this README** to include your new rule
5. **Submit a pull request** with a clear description

### Rule Writing Guidelines

- Be specific and actionable
- Include examples where helpful
- Define clear checklists and criteria
- Specify when rules apply (always vs. context-specific)
- Use consistent formatting and structure
- Reference industry standards and best practices

## 📝 License

This project is open source. Please check the license file for details.

## 🔗 Related Resources

- [Cursor IDE Documentation](https://cursor.sh/docs)
- [AI Agent Configuration](https://cursor.sh/docs/agent-rules)

## 📊 Rule Statistics

- **Total Rules**: 15
- **Always Applied**: 2
- **Language-Specific**: 5
- **Domain-Specific**: 8

---

**Note**: These rules are designed to enhance AI assistant behavior in software development contexts. They should be adapted to your team's specific needs and conventions.
