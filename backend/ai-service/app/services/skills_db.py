"""Skills dictionary (French + English).

Each entry:  "Canonical name": (category, [aliases], [case-sensitive aliases])

- aliases are written lowercase WITHOUT accents; they are matched on normalized text.
  A space inside an alias also matches a hyphen ("problem solving" = "problem-solving").
- case-sensitive aliases are for short or ambiguous words (Go, R, C, AI...) and are
  matched on the original-case text, so "go to market" is not read as the Go language.

To add a skill, add a line here. Nothing else needs to change.
"""

SKILLS: dict[str, tuple[str, list[str], list[str]]] = {
    # ---------------- Programming languages ----------------
    "Python": ("programming", ["python", "python3"], []),
    "Java": ("programming", ["java", "java ee", "jakarta ee", "j2ee"], []),
    "JavaScript": ("programming", ["javascript", "ecmascript", "es6", "js"], []),
    "TypeScript": ("programming", ["typescript"], []),
    "C": ("programming", ["langage c"], ["C"]),
    "C++": ("programming", ["c++", "cpp"], []),
    "C#": ("programming", ["c#", "csharp", "c sharp"], []),
    "Go": ("programming", ["golang"], ["Go"]),
    "Rust": ("programming", ["rust"], []),
    "Kotlin": ("programming", ["kotlin"], []),
    "Swift": ("programming", ["swift"], []),
    "Dart": ("programming", ["dart"], []),
    "PHP": ("programming", ["php"], []),
    "Ruby": ("programming", ["ruby"], []),
    "Scala": ("programming", ["scala"], []),
    "R": ("programming", ["langage r"], ["R"]),
    "MATLAB": ("programming", ["matlab"], []),
    "Bash": ("programming", ["bash", "shell scripting", "shell script", "scripts shell"], []),

    # ---------------- Web / frontend ----------------
    "HTML": ("web", ["html", "html5"], []),
    "CSS": ("web", ["css", "css3"], []),
    "React": ("web", ["react", "react.js", "reactjs"], []),
    "Angular": ("web", ["angular", "angularjs"], []),
    "Vue.js": ("web", ["vue.js", "vuejs", "vue 3", "vue 2"], []),
    "Next.js": ("web", ["next.js", "nextjs"], []),
    "Node.js": ("web", ["node.js", "nodejs", "node js"], []),
    "Express.js": ("web", ["express.js", "expressjs", "express js"], []),
    "Tailwind CSS": ("web", ["tailwind", "tailwindcss", "tailwind css"], []),
    "Bootstrap": ("web", ["bootstrap"], []),
    "Sass": ("web", ["sass", "scss"], []),
    "jQuery": ("web", ["jquery"], []),
    "Redux": ("web", ["redux"], []),
    "WordPress": ("web", ["wordpress"], []),

    # ---------------- Backend / frameworks ----------------
    "Spring Boot": ("backend", ["spring boot", "springboot"], []),
    "Spring": ("backend", ["spring framework", "spring mvc", "spring security", "spring data"], ["Spring"]),
    "Hibernate": ("backend", ["hibernate"], []),
    "JPA": ("backend", ["jpa", "spring data jpa"], []),
    "Django": ("backend", ["django"], []),
    "Flask": ("backend", ["flask"], []),
    "FastAPI": ("backend", ["fastapi", "fast api"], []),
    "Laravel": ("backend", ["laravel"], []),
    "Symfony": ("backend", ["symfony"], []),
    ".NET": ("backend", [".net", "dotnet", ".net core"], []),
    "ASP.NET": ("backend", ["asp.net", "asp.net core", "asp net"], []),
    "Ruby on Rails": ("backend", ["ruby on rails", "rails"], []),
    "REST API": ("backend", ["rest api", "rest apis", "api rest", "apis rest", "restful", "api restful"], ["REST"]),
    "GraphQL": ("backend", ["graphql"], []),
    "Microservices": ("backend", ["microservices", "microservice", "micro-services", "micro services"], []),
    "JWT": ("backend", ["jwt", "json web token"], []),
    "OAuth": ("backend", ["oauth", "oauth2", "oauth 2.0"], []),
    "Kafka": ("backend", ["kafka", "apache kafka"], []),
    "RabbitMQ": ("backend", ["rabbitmq", "rabbit mq"], []),
    "Maven": ("backend", ["maven"], []),
    "Gradle": ("backend", ["gradle"], []),

    # ---------------- Mobile ----------------
    "Flutter": ("mobile", ["flutter"], []),
    "Android": ("mobile", ["android", "android studio"], []),
    "iOS": ("mobile", ["ios"], []),
    "React Native": ("mobile", ["react native", "react-native"], []),
    "Jetpack Compose": ("mobile", ["jetpack compose"], []),
    "SwiftUI": ("mobile", ["swiftui"], []),
    "Xamarin": ("mobile", ["xamarin"], []),
    "Ionic": ("mobile", ["ionic"], []),
    "Firebase": ("mobile", ["firebase", "firestore"], []),

    # ---------------- Databases ----------------
    "SQL": ("database", ["sql"], []),
    "MySQL": ("database", ["mysql"], []),
    "PostgreSQL": ("database", ["postgresql", "postgres", "postgre sql"], []),
    "Oracle Database": ("database", ["oracle", "oracle db", "oracle database"], []),
    "PL/SQL": ("database", ["pl/sql", "plsql"], []),
    "SQL Server": ("database", ["sql server", "mssql", "microsoft sql server"], []),
    "SQLite": ("database", ["sqlite"], []),
    "MongoDB": ("database", ["mongodb", "mongo db", "mongo"], []),
    "Redis": ("database", ["redis"], []),
    "Cassandra": ("database", ["cassandra"], []),
    "Elasticsearch": ("database", ["elasticsearch", "elastic search"], []),
    "NoSQL": ("database", ["nosql", "no sql"], []),

    # ---------------- DevOps / cloud / tools ----------------
    "Git": ("devops", ["git"], []),
    "GitHub": ("devops", ["github"], []),
    "GitLab": ("devops", ["gitlab"], []),
    "Docker": ("devops", ["docker", "docker compose", "docker-compose"], []),
    "Kubernetes": ("devops", ["kubernetes", "k8s"], []),
    "CI/CD": ("devops", ["ci/cd", "ci cd", "integration continue", "continuous integration",
                         "deploiement continu", "continuous delivery", "continuous deployment"], []),
    "Jenkins": ("devops", ["jenkins"], []),
    "GitHub Actions": ("devops", ["github actions"], []),
    "GitLab CI": ("devops", ["gitlab ci", "gitlab-ci"], []),
    "Terraform": ("devops", ["terraform"], []),
    "Ansible": ("devops", ["ansible"], []),
    "Linux": ("devops", ["linux", "ubuntu", "debian", "centos"], []),
    "Nginx": ("devops", ["nginx"], []),
    "AWS": ("devops", ["amazon web services"], ["AWS"]),
    "Azure": ("devops", ["azure", "microsoft azure"], []),
    "Google Cloud": ("devops", ["google cloud", "gcp", "google cloud platform"], []),
    "Cloud": ("devops", ["cloud computing", "cloud"], []),
    "DevOps": ("devops", ["devops"], []),
    "Jira": ("tools", ["jira"], []),
    "Confluence": ("tools", ["confluence"], []),
    "Trello": ("tools", ["trello"], []),
    "Notion": ("tools", ["notion.so"], ["Notion"]),
    "Slack": ("tools", ["slack"], []),
    "Asana": ("tools", ["asana"], []),
    "Microsoft Project": ("tools", ["ms project", "microsoft project"], []),
    "Postman": ("tools", ["postman"], []),
    "Figma": ("tools", ["figma"], []),
    "Excel": ("tools", ["excel", "microsoft excel", "ms excel"], []),

    # ---------------- Data / AI ----------------
    "Machine Learning": ("data_ai", ["machine learning", "apprentissage automatique"], ["ML"]),
    "Deep Learning": ("data_ai", ["deep learning", "apprentissage profond", "neural networks",
                                  "reseaux de neurones", "cnn", "cnns", "convolutional neural networks",
                                  "reseaux de neurones convolutifs", "rnn", "lstm"], []),
    "NLP": ("data_ai", ["natural language processing", "traitement du langage naturel",
                        "traitement automatique du langage"], ["NLP", "TALN"]),
    "Computer Vision": ("data_ai", ["computer vision", "vision par ordinateur"], []),
    "LLM": ("data_ai", ["llm", "llms", "large language model", "large language models",
                        "grands modeles de langage"], []),
    "Generative AI": ("data_ai", ["generative ai", "ia generative", "genai", "gen ai"], []),
    "Artificial Intelligence": ("data_ai", ["artificial intelligence", "intelligence artificielle"], ["AI", "IA"]),
    "RAG": ("data_ai", ["retrieval augmented generation", "retrieval-augmented generation"], ["RAG"]),
    "TensorFlow": ("data_ai", ["tensorflow"], []),
    "PyTorch": ("data_ai", ["pytorch"], []),
    "Keras": ("data_ai", ["keras"], []),
    "Scikit-learn": ("data_ai", ["scikit-learn", "scikit learn", "sklearn"], []),
    "Pandas": ("data_ai", ["pandas"], []),
    "NumPy": ("data_ai", ["numpy"], []),
    "Matplotlib": ("data_ai", ["matplotlib", "seaborn"], []),
    "Hugging Face": ("data_ai", ["hugging face", "huggingface"], []),
    "LangChain": ("data_ai", ["langchain"], []),
    "OpenCV": ("data_ai", ["opencv"], []),
    "spaCy": ("data_ai", ["spacy"], []),
    "NLTK": ("data_ai", ["nltk"], []),
    "OCR": ("data_ai", ["tesseract"], ["OCR"]),
    "Data Science": ("data_ai", ["data science"], []),
    "Data Analysis": ("data_ai", ["data analysis", "analyse de donnees", "data analytics", "analyse des donnees"], []),
    "Data Visualization": ("data_ai", ["data visualization", "data visualisation", "visualisation de donnees",
                                       "visualisation des donnees", "dataviz"], []),
    "Power BI": ("data_ai", ["power bi", "powerbi"], []),
    "Tableau": ("data_ai", ["tableau software", "tableau desktop", "tableau public", "tableau server"], []),
    "Big Data": ("data_ai", ["big data"], []),
    "Apache Spark": ("data_ai", ["apache spark", "pyspark", "spark"], []),
    "Hadoop": ("data_ai", ["hadoop"], []),
    "ETL": ("data_ai", ["etl"], []),
    "Statistics": ("data_ai", ["statistics", "statistiques", "statistique"], []),
    "Jupyter": ("data_ai", ["jupyter", "jupyter notebook"], []),

    # ---------------- Methods / engineering practices ----------------
    "Agile": ("methodology", ["agile", "methodologie agile", "methodes agiles", "methode agile"], []),
    "Scrum": ("methodology", ["scrum"], []),
    "Kanban": ("methodology", ["kanban"], []),
    "TDD": ("methodology", ["tdd", "test driven development", "test-driven development"], []),
    "Unit Testing": ("methodology", ["unit testing", "unit tests", "unit test", "tests unitaires", "test unitaire",
                                     "junit", "pytest", "jest", "mockito"], []),
    "UML": ("methodology", ["uml"], []),
    "Merise": ("methodology", ["merise"], []),
    "OOP": ("methodology", ["oop", "poo", "programmation orientee objet", "object-oriented programming",
                            "object oriented programming", "oriente objet"], []),
    "Design Patterns": ("methodology", ["design patterns", "design pattern", "patrons de conception"], []),
    "Clean Architecture": ("methodology", ["clean architecture"], []),
    "MVC": ("methodology", ["mvc", "mvvm"], []),
    "Cybersecurity": ("methodology", ["cybersecurity", "cybersecurite", "securite informatique", "owasp",
                                      "cyber security", "information security", "securite des systemes",
                                      "secure systems", "systemes securises"], []),
    "Networking": ("methodology", ["reseaux informatiques", "computer networks", "networking", "tcp/ip",
                                   "network protocols", "protocoles reseau", "protocoles reseaux"], []),
    "Cryptography": ("methodology", ["cryptography", "cryptographie", "chiffrement", "encryption"], ["AES", "RSA"]),
    "Vulnerability Assessment": ("methodology", ["vulnerability analysis", "vulnerability assessment",
                                                 "analyse de vulnerabilites", "analyse des vulnerabilites",
                                                 "vulnerability scanning", "gestion des vulnerabilites"], []),
    "Multi-Factor Authentication": ("methodology", ["multi-factor authentication", "multi factor authentication",
                                                    "authentification multifacteur",
                                                    "authentification multi-facteurs"], ["MFA", "2FA"]),
    "Scyther": ("methodology", ["scyther", "scyther tool"], []),
    "Trivy": ("devops", ["trivy"], []),
    "MetalLB": ("devops", ["metallb"], []),
    "Project Management": ("methodology", ["project management", "gestion de projet", "gestion de projets"], []),

    # ---------------- Soft skills ----------------
    "Communication": ("soft_skills", ["communication", "communicative", "bon relationnel"], []),
    "Teamwork": ("soft_skills", ["teamwork", "team work", "team player", "travail en equipe", "esprit d'equipe",
                                 "work in a team", "working in a team", "collaboratif", "collaborative"], []),
    "Leadership": ("soft_skills", ["leadership"], []),
    "Problem Solving": ("soft_skills", ["problem solving", "resolution de problemes", "resolution des problemes"], []),
    "Analytical Thinking": ("soft_skills", ["esprit d'analyse", "capacite d'analyse", "analytical skills",
                                            "analytical thinking", "esprit analytique"], []),
    "Autonomy": ("soft_skills", ["autonomie", "autonome", "autonomous", "self-motivated", "self motivated",
                                 "work independently", "travailler de maniere autonome"], []),
    "Adaptability": ("soft_skills", ["adaptabilite", "adaptability", "capacite d'adaptation", "flexibilite",
                                     "flexibility"], []),
    "Time Management": ("soft_skills", ["time management", "gestion du temps", "sens de l'organisation", "well organized",
                                        "bien organise"], []),
    "Creativity": ("soft_skills", ["creativite", "creativity", "creatif", "creative"], []),
    "Attention to Detail": ("soft_skills", ["rigueur", "rigoureux", "rigoureuse", "attention to detail",
                                            "detail-oriented", "detail oriented"], []),

    # ---------------- Spoken languages ----------------
    "English": ("languages", ["english", "anglais", "toeic", "ielts", "toefl"], []),
    "French": ("languages", ["french", "francais"], []),
    "Arabic": ("languages", ["arabic", "arabe"], []),
    "German": ("languages", ["german", "allemand"], []),
    "Spanish": ("languages", ["spanish", "espagnol"], []),
    "Italian": ("languages", ["italian", "italien"], []),
    "Portuguese": ("languages", ["portuguese", "portugais"], []),
    "Chinese": ("languages", ["chinese", "chinois", "mandarin"], []),
    "Japanese": ("languages", ["japanese", "japonais"], []),
    "Russian": ("languages", ["russian", "russe"], []),
    "Turkish": ("languages", ["turkish", "turc"], []),
}

# ---------------------------------------------------------------------------
# Extended dictionary: more IT, plus design, engineering and business skills.
# ---------------------------------------------------------------------------
SKILLS.update({
    # ---- Programming ----
    "Perl": ("programming", ["perl"], []),
    "Lua": ("programming", ["lua"], []),
    "Haskell": ("programming", ["haskell"], []),
    "Elixir": ("programming", ["elixir"], []),
    "Clojure": ("programming", ["clojure"], []),
    "Objective-C": ("programming", ["objective-c", "objective c"], []),
    "Assembly": ("programming", ["assembleur", "assembly language", "langage assembleur"], []),
    "COBOL": ("programming", ["cobol"], []),
    "Fortran": ("programming", ["fortran"], []),
    "VBA": ("programming", ["vba", "excel vba", "macros vba"], []),
    "Visual Basic": ("programming", ["visual basic", "vb.net"], []),
    "PowerShell": ("programming", ["powershell"], []),
    "Solidity": ("programming", ["solidity"], []),
    "Groovy": ("programming", ["groovy"], []),
    "Julia": ("programming", ["julia lang", "langage julia"], []),
    "Prolog": ("programming", ["prolog"], []),
    "Algorithms": ("programming", ["algorithmique", "algorithms", "algorithmics", "data structures",
                                   "structures de donnees", "algorithmes"], []),

    # ---- Web ----
    "Svelte": ("web", ["svelte", "sveltekit"], []),
    "Nuxt.js": ("web", ["nuxt", "nuxt.js", "nuxtjs"], []),
    "Three.js": ("web", ["three.js", "threejs"], []),
    "D3.js": ("web", ["d3.js", "d3js"], []),
    "Webpack": ("web", ["webpack"], []),
    "Vite": ("web", ["vitejs", "vite.js"], []),
    "Material UI": ("web", ["material ui", "material-ui", "mui", "material design"], []),
    "Responsive Design": ("web", ["responsive design", "responsive web design", "design responsive"], []),
    "Web Accessibility": ("web", ["accessibilite web", "web accessibility", "wcag"], []),
    "Thymeleaf": ("web", ["thymeleaf"], []),
    "JSP": ("web", ["jsp", "servlets", "servlet", "jsf"], []),
    "Blazor": ("web", ["blazor"], []),
    "Drupal": ("web", ["drupal"], []),
    "Shopify": ("web", ["shopify"], []),
    "Magento": ("web", ["magento"], []),
    "PrestaShop": ("web", ["prestashop"], []),

    # ---- Backend ----
    "NestJS": ("backend", ["nestjs", "nest.js"], []),
    "Quarkus": ("backend", ["quarkus"], []),
    "gRPC": ("backend", ["grpc"], []),
    "WebSocket": ("backend", ["websocket", "websockets", "socket.io"], []),
    "SOAP": ("backend", ["soap web services", "web services soap", "services web soap"], ["SOAP"]),
    "OpenAPI": ("backend", ["openapi", "swagger"], []),
    "Keycloak": ("backend", ["keycloak"], []),
    "Celery": ("backend", ["celery"], []),
    "Tomcat": ("backend", ["tomcat", "apache tomcat"], []),
    "Prisma": ("backend", ["prisma orm"], ["Prisma"]),
    "Sequelize": ("backend", ["sequelize"], []),
    "Entity Framework": ("backend", ["entity framework", "ef core"], []),
    "Supabase": ("backend", ["supabase"], []),
    "Serverless": ("backend", ["serverless"], []),

    # ---- Mobile / games ----
    "Expo": ("mobile", ["expo go", "expo sdk"], ["Expo"]),
    "Bloc": ("mobile", ["flutter bloc", "flutter_bloc", "bloc pattern"], ["BLoC"]),
    "Riverpod": ("mobile", ["riverpod"], []),
    "GetX": ("mobile", ["getx"], []),
    "Unity": ("mobile", ["unity3d", "unity 3d", "unity engine"], ["Unity"]),
    "Unreal Engine": ("mobile", ["unreal engine", "unreal engine 5", "ue5"], []),

    # ---- Databases ----
    "MariaDB": ("database", ["mariadb"], []),
    "DynamoDB": ("database", ["dynamodb"], []),
    "Neo4j": ("database", ["neo4j"], []),
    "Snowflake": ("database", ["snowflake"], []),
    "BigQuery": ("database", ["bigquery", "big query"], []),
    "Data Modeling": ("database", ["data modeling", "data modelling", "modelisation des donnees",
                                   "modelisation de donnees"], []),

    # ---- DevOps / cloud / QA ----
    "Helm": ("devops", ["helm charts", "helm chart"], ["Helm"]),
    "Prometheus": ("devops", ["prometheus"], []),
    "Grafana": ("devops", ["grafana"], []),
    "ELK Stack": ("devops", ["elk stack", "elastic stack", "kibana", "logstash"], ["ELK"]),
    "SonarQube": ("devops", ["sonarqube", "sonar"], []),
    "Argo CD": ("devops", ["argocd", "argo cd"], []),
    "OpenShift": ("devops", ["openshift"], []),
    "Bitbucket": ("devops", ["bitbucket"], []),
    "SVN": ("devops", ["svn", "subversion"], []),
    "Azure DevOps": ("devops", ["azure devops"], []),
    "AWS EC2": ("devops", ["aws ec2", "amazon ec2"], ["EC2"]),
    "AWS S3": ("devops", ["aws s3", "amazon s3"], ["S3"]),
    "AWS Lambda": ("devops", ["aws lambda", "lambda functions"], []),
    "Heroku": ("devops", ["heroku"], []),
    "Vercel": ("devops", ["vercel"], []),
    "Netlify": ("devops", ["netlify"], []),
    "VMware": ("devops", ["vmware", "vsphere"], []),
    "Windows Server": ("devops", ["windows server"], []),
    "Active Directory": ("devops", ["active directory"], []),
    "Virtualization": ("devops", ["virtualisation", "virtualization"], []),
    "Cisco": ("devops", ["cisco", "ccna", "ccnp"], []),
    "Software Testing": ("devops", ["software testing", "test logiciel", "tests logiciels", "quality assurance",
                                    "assurance qualite logicielle", "tests fonctionnels", "functional testing",
                                    "integration testing", "tests d'integration"], ["QA"]),
    "Selenium": ("devops", ["selenium"], []),
    "Cypress": ("devops", ["cypress"], []),
    "Playwright": ("devops", ["playwright"], []),
    "JMeter": ("devops", ["jmeter"], []),
    "Cucumber": ("devops", ["cucumber", "gherkin"], []),

    # ---- Data / AI ----
    "XGBoost": ("data_ai", ["xgboost", "lightgbm", "catboost"], []),
    "Transformers": ("data_ai", ["transformers", "transformer models"], ["BERT"]),
    "Prompt Engineering": ("data_ai", ["prompt engineering", "ingenierie de prompt", "ingenierie des prompts"], []),
    "OpenAI API": ("data_ai", ["openai api", "api openai", "chatgpt api"], []),
    "MLOps": ("data_ai", ["mlops"], []),
    "MLflow": ("data_ai", ["mlflow"], []),
    "Apache Airflow": ("data_ai", ["airflow", "apache airflow"], []),
    "dbt": ("data_ai", ["data build tool"], ["dbt"]),
    "Data Engineering": ("data_ai", ["data engineering", "ingenierie des donnees", "data pipelines",
                                     "pipelines de donnees"], []),
    "Data Warehouse": ("data_ai", ["data warehouse", "datawarehouse", "entrepot de donnees",
                                   "entrepots de donnees", "data warehousing"], []),
    "Data Mining": ("data_ai", ["data mining", "fouille de donnees"], []),
    "Reinforcement Learning": ("data_ai", ["reinforcement learning", "apprentissage par renforcement"], []),
    "YOLO": ("data_ai", ["yolov5", "yolov8", "yolov11"], ["YOLO"]),
    "Streamlit": ("data_ai", ["streamlit"], []),
    "Looker Studio": ("data_ai", ["looker studio", "google data studio", "looker"], []),
    "Qlik": ("data_ai", ["qlikview", "qlik sense", "qlik"], []),
    "SAS": ("data_ai", ["sas programming", "sas base", "logiciel sas", "sas enterprise guide"], []),
    "SPSS": ("data_ai", ["spss"], []),
    "Talend": ("data_ai", ["talend"], []),
    "DAX": ("data_ai", ["power query"], ["DAX"]),
    "Vector Databases": ("data_ai", ["vector database", "vector databases", "base de donnees vectorielle",
                                     "pinecone", "chromadb", "faiss", "qdrant", "weaviate"], []),

    # ---- Methods / engineering practices ----
    "Waterfall": ("methodology", ["cycle en v", "waterfall"], []),
    "DDD": ("methodology", ["domain driven design", "domain-driven design"], ["DDD"]),
    "SOLID": ("methodology", ["solid principles", "principes solid"], ["SOLID"]),
    "Code Review": ("methodology", ["code review", "code reviews", "revue de code", "revues de code"], []),
    "System Design": ("methodology", ["system design", "software architecture", "architecture logicielle"], []),
    "ITIL": ("methodology", ["itil"], []),
    "Lean": ("methodology", ["lean management", "lean manufacturing", "lean six sigma"], []),
    "Six Sigma": ("methodology", ["six sigma", "6 sigma"], []),
    "PMP": ("methodology", ["project management professional"], ["PMP"]),
    "PRINCE2": ("methodology", ["prince2"], []),
    "Risk Management": ("methodology", ["risk management", "gestion des risques", "management des risques"], []),
    "Quality Management": ("methodology", ["quality management", "gestion de la qualite", "management de la qualite",
                                           "iso 9001"], []),
    "Penetration Testing": ("methodology", ["penetration testing", "pentest", "pentesting", "tests d'intrusion",
                                            "test d'intrusion"], []),
    "Embedded Systems": ("engineering", ["embedded systems", "systemes embarques", "systeme embarque",
                                         "embedded software", "logiciel embarque", "rtos", "freertos"], []),
    "IoT": ("engineering", ["internet of things", "internet des objets"], ["IoT", "IOT"]),
    "Arduino": ("engineering", ["arduino"], []),
    "Raspberry Pi": ("engineering", ["raspberry pi", "raspberry"], []),
    "STM32": ("engineering", ["stm32"], []),
    "Blockchain": ("engineering", ["blockchain"], []),
    "Robotics": ("engineering", ["robotics", "robotique", "ros2"], ["ROS"]),

    # ---- Design / CAD ----
    "UX Design": ("design", ["ux design", "ux/ui", "ui/ux", "ux ui", "ui ux", "user experience",
                             "experience utilisateur", "ux research"], []),
    "UI Design": ("design", ["ui design", "interface design", "conception d'interfaces"], []),
    "Wireframing": ("design", ["wireframing", "wireframes", "maquettage", "prototypage", "prototyping",
                               "maquettes"], []),
    "Adobe Photoshop": ("design", ["photoshop", "adobe photoshop"], []),
    "Adobe Illustrator": ("design", ["adobe illustrator"], ["Illustrator"]),
    "Adobe InDesign": ("design", ["indesign", "adobe indesign"], []),
    "Adobe XD": ("design", ["adobe xd"], []),
    "Adobe Premiere Pro": ("design", ["premiere pro", "adobe premiere"], []),
    "After Effects": ("design", ["after effects"], []),
    "Canva": ("design", ["canva"], []),
    "Blender": ("design", ["blender"], []),
    "AutoCAD": ("engineering", ["autocad"], []),
    "SolidWorks": ("engineering", ["solidworks", "solid works"], []),
    "CATIA": ("engineering", ["catia"], []),
    "Revit": ("engineering", ["revit"], []),
    "Simulink": ("engineering", ["simulink"], []),
    "LabVIEW": ("engineering", ["labview"], []),
    "ANSYS": ("engineering", ["ansys"], []),

    # ---- Business, office, finance, marketing, HR ----
    "Microsoft Office": ("business", ["microsoft office", "ms office", "pack office", "suite office",
                                      "office 365", "microsoft 365"], []),
    "Microsoft Word": ("business", ["microsoft word", "ms word"], []),
    "PowerPoint": ("business", ["powerpoint", "power point"], []),
    "Google Workspace": ("business", ["google workspace", "g suite", "gsuite"], []),
    "ERP": ("business", ["erp", "progiciel de gestion integre"], []),
    "SAP": ("business", ["sap s/4hana", "sap erp", "sap fico", "sap mm", "sap sd", "sap hana"], ["SAP"]),
    "Odoo": ("business", ["odoo", "openerp"], []),
    "Salesforce": ("business", ["salesforce"], []),
    "CRM": ("business", ["crm", "gestion de la relation client", "customer relationship management"], []),
    "HubSpot": ("business", ["hubspot"], []),
    "Sage": ("business", ["sage 100", "sage x3", "sage comptabilite", "sage paie"], []),
    "Accounting": ("business", ["comptabilite", "accounting", "comptabilite generale", "bookkeeping"], []),
    "Financial Analysis": ("business", ["financial analysis", "analyse financiere", "financial modeling",
                                       "modelisation financiere"], []),
    "Management Control": ("business", ["controle de gestion", "management control", "budgeting",
                                        "gestion budgetaire", "reporting financier", "financial reporting"], []),
    "Auditing": ("business", ["audit financier", "audit interne", "internal audit", "auditing", "commissariat aux comptes"], []),
    "Taxation": ("business", ["fiscalite", "taxation", "tax law", "droit fiscal"], []),
    "Business Analysis": ("business", ["business analysis", "analyse metier", "business analyst",
                                       "analyse des besoins", "requirements analysis", "cahier des charges"], []),
    "Product Management": ("business", ["product management", "product owner", "gestion de produit",
                                        "product manager"], []),
    "Supply Chain": ("business", ["supply chain", "chaine logistique", "logistique", "logistics"], []),
    "Procurement": ("business", ["procurement", "purchasing", "achats", "approvisionnement"], []),
    "Recruitment": ("business", ["talent acquisition", "sourcing de candidats", "processus de recrutement",
                                 "recruitment process", "charge de recrutement", "chargee de recrutement",
                                 "recruiter", "recruteur", "recruteuse", "techniques de recrutement",
                                 "conduite d'entretiens", "end-to-end recruitment", "recrutement et selection"], []),
    "Payroll": ("business", ["payroll", "paie", "gestion de la paie"], []),
    "Human Resources": ("business", ["ressources humaines", "human resources", "gestion des ressources humaines",
                                     "grh", "sirh"], []),
    "Digital Marketing": ("business", ["digital marketing", "marketing digital", "webmarketing", "web marketing",
                                       "e-marketing", "marketing numerique"], []),
    "SEO": ("business", ["seo", "referencement naturel", "search engine optimization"], []),
    "Google Ads": ("business", ["google ads", "adwords", "google adwords"], []),
    "Google Analytics": ("business", ["google analytics", "ga4"], []),
    "Social Media": ("business", ["social media", "reseaux sociaux", "community management", "community manager",
                                  "social media marketing"], []),
    "Content Marketing": ("business", ["content marketing", "marketing de contenu", "copywriting",
                                       "redaction web", "content creation", "creation de contenu"], []),
    "Sales": ("business", ["sales", "techniques de vente", "prospection commerciale", "prospection",
                           "business development", "developpement commercial", "b2b sales"], []),
    "Negotiation": ("business", ["negotiation", "negociation", "negociation commerciale"], []),
    "Customer Service": ("business", ["customer service", "service client", "relation client", "customer support",
                                      "support client"], []),
    "E-commerce": ("business", ["e-commerce", "ecommerce", "commerce electronique"], []),
    "Microsoft Dynamics": ("business", ["microsoft dynamics", "dynamics 365", "ms dynamics"], []),
    "Dolibarr": ("business", ["dolibarr"], []),
    "Zoho": ("business", ["zoho", "zoho crm", "zoho books"], []),
    "Mailchimp": ("business", ["mailchimp", "email marketing", "emailing"], []),
    "Semrush": ("business", ["semrush"], []),
    "Ahrefs": ("business", ["ahrefs"], []),
    "Hootsuite": ("business", ["hootsuite"], []),
    "Tekla Structures": ("engineering", ["tekla structures", "tekla"], []),
    "ETABS": ("engineering", ["etabs"], []),
    "Robot Structural Analysis": ("engineering", ["robot structural analysis", "autodesk robot", "robot structural"], []),
    "Eurocodes": ("engineering", ["eurocodes", "eurocode"], []),
    "Structural Analysis": ("engineering", ["calcul de structures", "calcul des structures", "structural analysis",
                                            "dimensionnement des structures"], []),

    # ---- Soft skills ----
    "Critical Thinking": ("soft_skills", ["critical thinking", "esprit critique"], []),
    "Stress Management": ("soft_skills", ["stress management", "gestion du stress", "resistance au stress",
                                          "travail sous pression", "work under pressure"], []),
    "Decision Making": ("soft_skills", ["decision making", "decision-making", "prise de decision"], []),
    "Public Speaking": ("soft_skills", ["public speaking", "prise de parole en public", "prise de parole"], []),
    "Mentoring": ("soft_skills", ["mentoring", "mentorat", "coaching"], []),
    "Synthesis": ("soft_skills", ["esprit de synthese", "capacite de synthese", "sens de la synthese"], []),
    "Curiosity": ("soft_skills", ["curiosite", "curiosity", "curieux", "curieuse"], []),
    "Initiative": ("soft_skills", ["force de proposition", "sens de l'initiative", "proactive", "proactif",
                                   "proactivite", "proactivity"], []),
})

# "Knowing A means you know B": if a job asks for B and the CV only lists A,
# B counts as matched (with a little less credit, and a tip to name B explicitly).
IMPLIES: dict[str, list[str]] = {
    "MySQL": ["SQL"], "PostgreSQL": ["SQL"], "Oracle Database": ["SQL"], "SQL Server": ["SQL"],
    "SQLite": ["SQL"], "PL/SQL": ["SQL", "Oracle Database"],
    "MongoDB": ["NoSQL"], "Redis": ["NoSQL"], "Cassandra": ["NoSQL"],
    "Spring Boot": ["Spring", "Java"], "Spring": ["Java"], "Hibernate": ["Java", "JPA"], "JPA": ["Java"],
    "Maven": ["Java"],
    "Django": ["Python"], "Flask": ["Python"], "FastAPI": ["Python"], "Pandas": ["Python"],
    "NumPy": ["Python"], "Scikit-learn": ["Python", "Machine Learning"],
    "TensorFlow": ["Machine Learning", "Deep Learning"], "PyTorch": ["Machine Learning", "Deep Learning"],
    "Keras": ["Deep Learning"], "Deep Learning": ["Machine Learning"],
    "Cryptography": ["Cybersecurity"], "Vulnerability Assessment": ["Cybersecurity"],
    "Multi-Factor Authentication": ["Cybersecurity"], "Scyther": ["Cryptography"], "Trivy": ["Docker"],
    "MetalLB": ["Kubernetes"],
    "Machine Learning": ["Artificial Intelligence"], "LLM": ["NLP", "Artificial Intelligence"],
    "Generative AI": ["Artificial Intelligence"], "NLP": ["Artificial Intelligence"],
    "Computer Vision": ["Artificial Intelligence"], "spaCy": ["NLP"], "NLTK": ["NLP"],
    "Hugging Face": ["NLP"], "LangChain": ["LLM"], "RAG": ["LLM"], "OpenCV": ["Computer Vision"],
    "React": ["JavaScript"], "Vue.js": ["JavaScript"], "Angular": ["TypeScript"],
    "Next.js": ["React", "JavaScript"], "Node.js": ["JavaScript"], "Express.js": ["Node.js", "JavaScript"],
    "TypeScript": ["JavaScript"], "jQuery": ["JavaScript"], "Redux": ["React"],
    "React Native": ["React", "JavaScript"],
    "Tailwind CSS": ["CSS"], "Bootstrap": ["CSS"], "Sass": ["CSS"],
    "Flutter": ["Dart"], "Jetpack Compose": ["Kotlin", "Android"], "SwiftUI": ["Swift", "iOS"],
    "Laravel": ["PHP"], "Symfony": ["PHP"], "Ruby on Rails": ["Ruby"],
    "ASP.NET": [".NET", "C#"],
    "GitHub": ["Git"], "GitLab": ["Git"],
    "Jenkins": ["CI/CD"], "GitHub Actions": ["CI/CD"], "GitLab CI": ["CI/CD"],
    "AWS": ["Cloud"], "Azure": ["Cloud"], "Google Cloud": ["Cloud"],
    "Scrum": ["Agile"], "Kanban": ["Agile"], "TDD": ["Unit Testing"],
    "Apache Spark": ["Big Data"], "Hadoop": ["Big Data"],
    "Power BI": ["Data Visualization"], "Tableau": ["Data Visualization"], "Matplotlib": ["Data Visualization"],
    "Svelte": ["JavaScript"], "Nuxt.js": ["Vue.js", "JavaScript"], "Three.js": ["JavaScript"],
    "D3.js": ["JavaScript", "Data Visualization"], "NestJS": ["Node.js", "TypeScript"],
    "Quarkus": ["Java"], "Thymeleaf": ["Spring"], "JSP": ["Java"], "Groovy": ["Java"],
    "Entity Framework": [".NET"], "Blazor": [".NET", "C#"], "Unity": ["C#"],
    "Expo": ["React Native"], "Bloc": ["Flutter"], "Riverpod": ["Flutter"], "GetX": ["Flutter"],
    "MariaDB": ["SQL"], "Snowflake": ["SQL"], "BigQuery": ["SQL"], "DynamoDB": ["NoSQL"], "Neo4j": ["NoSQL"],
    "Helm": ["Kubernetes"], "OpenShift": ["Kubernetes"], "Argo CD": ["CI/CD", "Kubernetes"],
    "Azure DevOps": ["CI/CD", "Azure"], "Bitbucket": ["Git"],
    "AWS EC2": ["AWS"], "AWS S3": ["AWS"], "AWS Lambda": ["AWS", "Serverless"],
    "Selenium": ["Software Testing"], "Cypress": ["Software Testing"], "Playwright": ["Software Testing"],
    "JMeter": ["Software Testing"], "Cucumber": ["Software Testing"], "Unit Testing": ["Software Testing"],
    "XGBoost": ["Machine Learning"], "Transformers": ["NLP", "Deep Learning"],
    "Prompt Engineering": ["LLM"], "OpenAI API": ["LLM"], "MLflow": ["MLOps"], "MLOps": ["Machine Learning"],
    "Streamlit": ["Python"], "YOLO": ["Computer Vision", "Deep Learning"],
    "Reinforcement Learning": ["Machine Learning"], "Talend": ["ETL"], "Apache Airflow": ["Data Engineering"],
    "Looker Studio": ["Data Visualization"], "Qlik": ["Data Visualization"], "DAX": ["Power BI"],
    "Arduino": ["Embedded Systems"], "STM32": ["Embedded Systems"], "Raspberry Pi": ["IoT"],
    "Excel": ["Microsoft Office"], "Microsoft Word": ["Microsoft Office"], "PowerPoint": ["Microsoft Office"],
    "VBA": ["Excel"], "SAP": ["ERP"], "Odoo": ["ERP"], "Salesforce": ["CRM"], "HubSpot": ["CRM"],
    "SEO": ["Digital Marketing"], "Google Ads": ["Digital Marketing"], "Google Analytics": ["Digital Marketing"],
    "Social Media": ["Digital Marketing"], "Payroll": ["Human Resources"], "Recruitment": ["Human Resources"],
    "Adobe XD": ["UI Design"], "Figma": ["UI Design"], "PMP": ["Project Management"],
    "PRINCE2": ["Project Management"], "Penetration Testing": ["Cybersecurity"],
    "Microsoft Project": ["Project Management"], "Microsoft Dynamics": ["ERP"], "Dolibarr": ["ERP"],
    "Mailchimp": ["Digital Marketing"], "Semrush": ["SEO"], "Ahrefs": ["SEO"], "Hootsuite": ["Social Media"],
    "Robot Structural Analysis": ["Structural Analysis"], "ETABS": ["Structural Analysis"],
    "Tekla Structures": ["Structural Analysis"],
}

CATEGORY_LABELS = {
    "programming": {"en": "Programming languages", "fr": "Langages de programmation"},
    "web": {"en": "Web development", "fr": "Développement web"},
    "backend": {"en": "Backend & APIs", "fr": "Backend et API"},
    "mobile": {"en": "Mobile development", "fr": "Développement mobile"},
    "database": {"en": "Databases", "fr": "Bases de données"},
    "devops": {"en": "DevOps & cloud", "fr": "DevOps et cloud"},
    "tools": {"en": "Tools", "fr": "Outils"},
    "data_ai": {"en": "Data & AI", "fr": "Data et IA"},
    "methodology": {"en": "Methods & practices", "fr": "Méthodes et pratiques"},
    "soft_skills": {"en": "Soft skills", "fr": "Savoir-être"},
    "languages": {"en": "Languages", "fr": "Langues"},
    "design": {"en": "Design", "fr": "Design"},
    "engineering": {"en": "Engineering", "fr": "Ingénierie"},
    "business": {"en": "Business & management", "fr": "Gestion et business"},
    "other": {"en": "Other skills", "fr": "Autres compétences"},
}


def category_of(skill: str) -> str:
    """Category of a dictionary skill; 'other' for skills detected outside the dictionary."""
    entry = SKILLS.get(skill)
    return entry[0] if entry else "other"


# ---------------------------------------------------------------------------
# custom_skills.json: add skills without touching the code.
# ---------------------------------------------------------------------------
import json as _json  # noqa: E402
import logging as _logging  # noqa: E402
import unicodedata as _unicodedata  # noqa: E402
from pathlib import Path as _Path  # noqa: E402

CUSTOM_SKILLS_FILE = _Path(__file__).resolve().parents[2] / "custom_skills.json"
_log = _logging.getLogger("cvmatch.skills")


def _plain(text: str) -> str:
    decomposed = _unicodedata.normalize("NFKD", text)
    return "".join(c for c in decomposed if not _unicodedata.combining(c)).lower().strip()


def load_custom_skills(path: _Path = CUSTOM_SKILLS_FILE) -> int:
    """Merge skills from custom_skills.json into SKILLS / IMPLIES. Returns how many were loaded.

    Format:
    {
      "Odoo Studio": {"category": "business", "aliases": ["odoo studio"], "implies": ["Odoo"]},
      "Go": {"aliases": ["golang"], "case_sensitive": ["Go"]}
    }
    Aliases may contain accents and capitals; they are normalized automatically.
    """
    if not path.is_file():
        return 0
    try:
        data = _json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        _log.error("custom_skills.json ignored: %s", exc)
        return 0
    if not isinstance(data, dict):
        _log.error("custom_skills.json ignored: the top level must be an object {}.")
        return 0
    count = 0
    for name, spec in data.items():
        if name.startswith("_") or not isinstance(spec, dict):
            continue  # keys starting with _ are comments
        category = spec.get("category", "other")
        if category not in CATEGORY_LABELS:
            category = "other"
        aliases = [_plain(a) for a in spec.get("aliases", []) if isinstance(a, str) and a.strip()]
        if _plain(name) not in aliases:
            aliases.append(_plain(name))
        case_sensitive = [a for a in spec.get("case_sensitive", []) if isinstance(a, str) and a.strip()]
        if name in SKILLS:  # extend an existing skill
            old_cat, old_aliases, old_cs = SKILLS[name]
            SKILLS[name] = (old_cat if "category" not in spec else category,
                            sorted(set(old_aliases) | set(aliases)), sorted(set(old_cs) | set(case_sensitive)))
        else:
            SKILLS[name] = (category, aliases, case_sensitive)
        implies = [i for i in spec.get("implies", []) if isinstance(i, str)]
        if implies:
            IMPLIES[name] = sorted(set(IMPLIES.get(name, [])) | set(implies))
        count += 1
    _log.info("Loaded %d custom skill(s) from %s", count, path.name)
    return count


load_custom_skills()
