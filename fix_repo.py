import codecs

path = r'D:\Project GPMS\GPMS\GPMS.Api\Repositories\StudentRepository.cs'
with codecs.open(path, 'r', 'utf-8-sig') as f:
    text = f.read()

text = text.replace('s => s.Email == email', 's => s.Email.ToLower() == email.ToLower()')

with codecs.open(path, 'w', 'utf-8-sig') as f:
    f.write(text)
