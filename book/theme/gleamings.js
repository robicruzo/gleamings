// Gleamings: interactive skill map, stored in your browser's localStorage.
// Nothing leaves your machine.
(function () {
  "use strict";

  var STORAGE_KEY = "gleamings.skills.v1";

  var SKILLS = [
    { id: "basics", label: "Values, types & operators", ch: "0, 3" },
    { id: "functions", label: "Functions, closures & pipes", ch: "4" },
    { id: "types", label: "Custom types & pattern matching", ch: "5" },
    { id: "recursion", label: "Recursion & list patterns", ch: "6" },
    { id: "collections", label: "Collection pipelines", ch: "7" },
    { id: "errors", label: "Result, Option & use", ch: "8" },
    { id: "modules", label: "Generics, modules & opaque types", ch: "9" },
    { id: "testing", label: "Testing & TDD", ch: "10" },
    { id: "io", label: "Parsing & real-world I/O", ch: "11" },
    { id: "binary", label: "Strings & bit arrays", ch: "12" },
    { id: "processes", label: "Processes & messages", ch: "13" },
    { id: "actors", label: "Actors", ch: "14" },
    { id: "supervision", label: "Supervision & fault tolerance", ch: "15" },
    { id: "concurrency", label: "Concurrency patterns", ch: "16" },
    { id: "web", label: "Web services: HTTP & JSON", ch: "17" },
  ];

  var LEVELS = [
    "0 · never heard of it",
    "1 · heard of it",
    "2 · can follow along when reading",
    "3 · can do it with help or notes",
    "4 · can do it independently",
    "5 · can teach it and handle edge cases",
  ];

  function load() {
    try {
      return JSON.parse(window.localStorage.getItem(STORAGE_KEY)) || {};
    } catch (e) {
      return {};
    }
  }

  function save(state) {
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch (e) {
      /* private mode or storage disabled: the map just won't persist */
    }
  }

  function bar(level, width) {
    var filled = Math.round((level / 5) * width);
    return "█".repeat(filled) + "░".repeat(width - filled);
  }

  function picker(id, onChange) {
    var state = load();
    var wrap = document.createElement("span");
    wrap.className = "skill-picker";
    for (var i = 0; i <= 5; i++) {
      (function (level) {
        var b = document.createElement("button");
        b.type = "button";
        b.textContent = String(level);
        b.title = LEVELS[level];
        if ((state[id] || 0) === level) b.classList.add("on");
        b.addEventListener("click", function () {
          var s = load();
          s[id] = level;
          save(s);
          refreshAll();
          if (onChange) onChange(level);
        });
        wrap.appendChild(b);
      })(i);
    }
    return wrap;
  }

  function renderMap(container) {
    container.innerHTML = "";
    var state = load();

    var total = 0;
    SKILLS.forEach(function (s) {
      total += state[s.id] || 0;
    });
    var pct = Math.round((total / (SKILLS.length * 5)) * 100);

    var overall = document.createElement("div");
    overall.className = "skill-overall";
    overall.textContent =
      "Overall   " + bar(total / SKILLS.length, 20) + "   " + pct + "%";
    container.appendChild(overall);

    var table = document.createElement("table");
    table.className = "skill-table";
    var head = document.createElement("thead");
    head.innerHTML =
      "<tr><th>Skill</th><th>Ch.</th><th>Progress</th><th>Your level</th></tr>";
    table.appendChild(head);
    var body = document.createElement("tbody");

    SKILLS.forEach(function (s) {
      var level = state[s.id] || 0;
      var tr = document.createElement("tr");

      var name = document.createElement("td");
      name.textContent = s.label;
      var ch = document.createElement("td");
      ch.textContent = s.ch;
      var progress = document.createElement("td");
      progress.className = "skill-bar";
      progress.textContent = bar(level, 10) + " " + level + "/5";
      var pick = document.createElement("td");
      pick.appendChild(picker(s.id));

      tr.appendChild(name);
      tr.appendChild(ch);
      tr.appendChild(progress);
      tr.appendChild(pick);
      body.appendChild(tr);
    });
    table.appendChild(body);
    container.appendChild(table);
  }

  function renderCheck(el) {
    var id = el.getAttribute("data-skill");
    var skill = SKILLS.filter(function (s) {
      return s.id === id;
    })[0];
    if (!skill) return;
    el.innerHTML = "";
    var label = document.createElement("span");
    label.className = "label";
    label.textContent = skill.label + ": ";
    el.appendChild(label);
    el.appendChild(picker(id));
  }

  function refreshAll() {
    document.querySelectorAll(".skill-map").forEach(renderMap);
    document.querySelectorAll(".skill-check").forEach(renderCheck);
  }

  function resetButton() {
    document.querySelectorAll(".skill-reset").forEach(function (el) {
      el.addEventListener("click", function () {
        if (window.confirm("Reset every skill level to 0?")) {
          save({});
          refreshAll();
        }
      });
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      refreshAll();
      resetButton();
    });
  } else {
    refreshAll();
    resetButton();
  }
})();
