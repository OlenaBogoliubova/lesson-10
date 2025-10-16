1. Структура Проєктуmlops-train-automation

├── terraform/
│  ├── main.tf          
│  └── lambda/
│      ├── validate.py       
│      ├── log_metrics.py    
│      ├── validate.zip      
│      └── log_metrics.zip   
└── .gitlab-ci.yml      

2. Зібрати Lambda-архіви: перед запуском Terraform необхідно зібрати коди Lambda-функцій (.py) у ZIP-архіви. 
- перейти до директорії з кодом Lambda:Bashcd terraform/lambda
- створити архіви: Bashzip validate.zip validate.py zip log_metrics zip log_metrics.py

3. Розгорнути інфраструктуру через Terraform. Ці команди створюють у AWS акаунті всі необхідні ресурси (IAM ролі, Lambda-функції
та Step Function State Machine). Переконатися, що AWS CLI налаштований і має необхідні облікові дані (наприклад, через змінні 
середовища AWS_ACCESS_KEY_ID та AWS_SECRET_ACCESS_KEY). 

4. Terraform може запитати значення для змінної aws_region, якщо воно не визначене у variables.tf.
Зберегти ARN Step Function. Після успішного застосування, Terraform виведе step_function_arn. 
Це значення є важливим для налаштування GitLab CI.

4. Вручну запустити Step Function. Для перевірки робочого процесу:
Увійти до AWS Console, перейти до сервісу Step Functions, знайти State Machine з назвою mlops-train-automation-train-workflow 
Натиснути "Start execution". У полі Input ввести тестовий JSON.
  "source": "manual_test",
  "commit": "abcde123",
  "test_data": "sample_data_path"

Натиснути "Start execution". Перевірити графік State Machine та логи CloudWatch, щоб переконатися, що кроки ValidateData та 
LogMetrics виконані успішно.

5. Як працює GitLab CI Файл: gitlab-ci.yml містить job train-model, який відповідає за запуск робочого процесу.
Логіка CI/CD: Job train-model використовує образ amazon/aws-cli для доступу до сервісів AWS.
Він використовує команду aws stepfunctions start-execution. 
Назва виконання (--name) генерується динамічно (train- + поточна дата/час) для забезпечення унікальності. Вхідні параметри передаються у форматі JSON.
Необхідні змінні GitLab CI: Для роботи CI/CD job повинні бути налаштовані наступні змінні у CI/CD Settings GitLab проєкту:
Змінна (Призначення), AWS_ACCESS_KEY_ID (публічний ключ доступу), AWS.AWS_SECRET_ACCESS_KEY (секретний ключ доступу AWS),
AWS_REGION (регіон AWS (наприклад, eu-central-1), який використовується у Terraform), STEP_FUNCTION_ARNARN (Amazon Resource Name, 
Step Function, отриманий після terraform apply).

6. Приклад JSON, який передається через CI Job train-model автоматично формує JSON, використовуючи внутрішні змінні GitLab для 
відстеження джерела запуску та коміту:
  "source": "gitlab-ci",
  "commit": "<Значення змінної CI_COMMIT_SHORT_SHA>"

Цей JSON виступає вхідними даними для першого кроку Step Function (ValidateData).