# git release

Tek komutla release branch'i açar ve sürüm numarasını artırır.

```sh
git release develop
```

Komut şunları yapar:

1. `origin/develop`'un son halinden `release/1.0.0.673` branch'ini açar.
2. `package.json` ya da `pom.xml` içindeki sürümü `1.0.0.673` yapar.
3. `chore: version bump up, refs #ABC-123` mesajıyla commit atar.
4. Onay verirseniz push eder.

Yeni sürüm numarası, `origin` üzerindeki `release/` branch'lerine bakılarak bulunur. En son güncellenen release branch'inin serisi alınır (ör. `1.0.0`) ve o serinin en büyük numarası 1 artırılır. Base olarak develop, test ya da uat kullanılması sonucu değiştirmez.

## Kurulum

```sh
curl -fsSL https://raw.githubusercontent.com/nurullahkilic/git-release/main/install.sh | bash
```

Script `~/.local/bin/git-release` konumuna kurulur. Bu dizin PATH'te değilse `~/.zshrc` dosyasına eklenir. Git, PATH'teki `git-<isim>` dosyalarını alt komut olarak tanıdığı için kurulumdan sonra `git release` komutu çalışır.

Belirli bir sürümü kurmak için:

```sh
curl -fsSL https://raw.githubusercontent.com/nurullahkilic/git-release/main/install.sh | GIT_RELEASE_REF=v1.0.0 bash
```

Güncellemek için `git release update` yeterli.

Kurmadan tek seferlik çalıştırmak için:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/nurullahkilic/git-release/main/git-release) develop --dry-run
```

## Kullanım

```sh
git release develop                       # develop'tan release aç
git release uat --ref ABC-123             # commit ref'ini elle ver
git release develop --prefix 1.0.1        # belirli bir seriden devam et
git release develop --dry-run             # sadece hesapla, hiçbir şey değiştirme
git release develop --yes                 # onay sormadan (push dahil)
git release --help
```

| Seçenek | Açıklama |
| --- | --- |
| `--ref <JIRA>` | Commit mesajındaki ref. Verilmezse base'in son 30 commit'indeki ilk `#ABC-123` biçimli ref alınır, bulunamazsa sorulur. |
| `--prefix <seri>` | Sürüm serisi. Verilmezse en son güncellenen release branch'inin serisi kullanılır. Seride hiç branch yoksa numara `.1`'den başlar. |
| `--dry-run` | Özeti gösterir; branch açmaz, commit ve push yapmaz. |
| `-y`, `--yes` | Onay sorularını atlar. |

| Ortam değişkeni | Varsayılan |
| --- | --- |
| `GIT_RELEASE_REMOTE` | `origin` |
| `GIT_RELEASE_COMMIT_MESSAGE` | `chore: version bump up, refs #%s` (`%s` yerine ref gelir) |

## Ayrıntılar

- Çalışma alanında commit'lenmemiş değişiklik varsa ya da hesaplanan branch zaten varsa araç durur.
- `package.json` dosyasında yalnızca `"version"` değeri değişir. `package-lock.json`'a dokunulmaz. `npm version` kullanılmaz, çünkü 4 parçalı sürümleri kabul etmez.
- `pom.xml` dosyasında yalnızca projenin kendi `<version>` değeri değişir. `<parent>` ve bağımlılık sürümlerine dokunulmaz.
- Commit sırasında (ör. bir git hook yüzünden) hata olursa oluşturulan branch silinir ve başlangıçtaki branch'e dönülür.
- Push reddedilirse (aynı numarayı başka biri sizden önce aldıysa) ekranda yapılacaklar yazılır.

## Gereksinimler

macOS ya da Linux üzerinde bash 3.2+, git, perl ve curl. node ya da maven gerekmez.

## Lisans

MIT
