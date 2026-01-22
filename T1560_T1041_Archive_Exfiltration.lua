-- Фильтры создания архива и передачи данных на сторонний сервер

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get('AuditKey')
    destination = event:get ('Destination1')
    arch_data = event:get ('SentData')
    check_status = event:get('StatusExecution')
    operation = event:get('NameExecve')
    if (auid ~= 4294967295) and (key == 'arch') and (check_status == 'yes') and ((operation == 'tar') or (operation == '7z') or (operation == 'zip') or (operation == 'gzip'))  then
        return {arch_data=arch_data, auid=auid}
    end
end

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get('AuditKey')
    destination = event:get ('Destination1')
    sent_data = event:get ('SentData')
    check_status = event:get('StatusExecution')
    operation = event:get('NameExecve')
    if (auid ~= 4294967295) and (key == 'exfil') and (check_status == 'yes') and ((operation == 'curl') or (opera-tion == 'wget') or (operation == 'rsync') or (operation == 'scp') or (operation == 'rclone')) then
        return {sent_data=sent_data, auid=auid}
    end
end


-- Директория «Обнаружение T1560/T1041»

ID: 43ts44qv6
Children:
- Filter: T1560
  ParentID: 43ts44qv6
  ID: hf7ye8ks0
  Variables:
  - Name: data
    Expression: ep.arch_data
  Type: Filter
  Forking: true
- Filter: T1041 Exfiltration
  ParentID: 43ts44qv6
  Expression: vars.data == ep.sent_data
  ID: 16gwkd5v1
  Type: Filter
  PositivewaitMinutes: 30
  Forking: true
Type: Sequence
