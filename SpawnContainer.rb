mainFileName = "ioTest.java"
dockerfileDir = "./Dockerfiles/Java21"
submission = "./Submission/."
resources = "./Assignment Resources/."
compileOutputDir = "./Submission Compile Output"
maxCPUs = "0.25"
maxMemory = "30m"
maxStorage = "10m"

imageID = `sudo docker build -q #{dockerfileDir}`.strip

containerID = `sudo docker create -i --cpus="#{maxCPUs}" -m #{maxMemory} --storage-opt size=#{maxStorage} -e MAIN_FILE=#{mainFileName} -e PHASE=Build #{imageID}`.strip
system("sudo", "docker", "cp", submission, "#{containerID}:/home/app")
system("sudo", "docker", "cp", resources, "#{containerID}:/home/app")

pid = fork {
  system("sudo", "docker", "start", containerID)
}

startTime = Time.now.to_i
processRunning = true
compileFailed = false
while processRunning
  if Time.now.to_i - startTime >= 30
    system("sudo", "docker", "kill", containerID)
    compileFailed = true
  end
  if ["exited", "created"].include?(`sudo docker container inspect -f '{{.State.Status}}' #{containerID}`.strip)
    processRunning = false
  end
  sleep(1)
end

if !compileFailed {
  system("sudo", "docker", "cp", "#{containerID}:/home/app/.", compileOutputDir)
  if File.exist?("#{compileOutputDir}/Build.sh")
    File.delete("#{compileOutputDir}/Build.sh")
  end
  if containerID
    system("sudo", "docker", "rm", containerID)
  end

  testNum = 1;
  Dir.children('./Input Files').sort.each do |filename| 
    begin
      input = File.open("./Input Files/#{filename}", "r")
      output = File.open("./Submission Output Files/#{testNum}.txt", "w")
      containerID = `sudo docker create -i --cpus="#{maxCPUs}" -m #{maxMemory} --storage-opt size=#{maxStorage} -e MAIN_FILE=#{mainFileName} -e PHASE=Run #{imageID}`.strip
      system("sudo", "docker", "cp", "#{compileOutputDir}/.", "#{containerID}:/home/app/")
      pid = fork {
        system("sudo", "docker", "start", "-i", containerID, in: input, out: output)
      }

      startTime = Time.now.to_i
      processRunning = true

      while processRunning
        if Time.now.to_i - startTime >= 30
          system("sudo", "docker", "kill", containerID)
        end
        if ["exited", "created"].include?(`sudo docker container inspect -f '{{.State.Status}}' #{containerID}`.strip)
          processRunning = false
        end
        sleep(1)
      end

      Process.wait(pid)
    ensure
      testNum += 1
      input.close
      output.close
      if containerID
        system("sudo", "docker", "rm", containerID)
      end
    end
  end
} else {
  if containerID
    system("sudo", "docker", "rm", containerID)
  end
}